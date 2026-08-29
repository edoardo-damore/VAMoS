#!/usr/bin/env python3
"""
audio_test.py — VAMoS automated MIDI sequencer + UART audio monitor.

Sends a sequence of MIDI notes to the FPGA (2 Mbaud) and plays back the
received audio through sounddevice. No keyboard input needed.

Usage:
    python3 audio_test.py [port] [options]

    port defaults: /dev/ttyUSB1 (Linux), /dev/cu.usbserial-<id>B (Mac), COMx (Windows)

Options:
    --sequence  scale | chromatic | twinkle | arpeggio  (default: scale)
    --bpm       tempo in BPM                            (default: 90)
    --velocity  MIDI velocity 1-127                     (default: 100)
    --gate      fraction of beat the note is held, 0-1  (default: 0.85)
    --loop      loop the sequence indefinitely

Dependencies: pip install pyserial sounddevice numpy
"""

import sys
import time
import threading
import argparse
import collections
import numpy as np

try:
    import serial
except ImportError:
    print("pyserial not found: pip install pyserial"); sys.exit(1)

try:
    import sounddevice as sd
except ImportError:
    print("sounddevice not found: pip install sounddevice"); sys.exit(1)

# ── Constants ─────────────────────────────────────────────────────────────────

BAUD_RATE   = 2_000_000
SAMPLE_RATE = 48828        # 100 MHz / 2048
BLOCK_SIZE  = 256
MIDI_CH     = 0
MAX_BYTES   = int(SAMPLE_RATE * 0.25) * 2   # 0.25 s audio buffer cap

NOTE_NAMES  = ['C','C#','D','D#','E','F','F#','G','G#','A','A#','B']

def note_name(n: int) -> str:
    return f"{NOTE_NAMES[n % 12]}{n // 12 - 1}"

# ── Built-in sequences: (midi_note | None, beats) ────────────────────────────

SEQUENCES = {
    'scale': [                          # C major up and down
        (60,1),(62,1),(64,1),(65,1),(67,1),(69,1),(71,1),(72,2),
        (72,1),(71,1),(69,1),(67,1),(65,1),(64,1),(62,1),(60,2),
    ],
    'chromatic': (                      # chromatic up C4→C5, down C5→C4
        [(60 + i, 0.5) for i in range(13)] +
        [(60 + 11 - i, 0.5) for i in range(12)]
    ),
    'twinkle': [                        # Twinkle Twinkle (pitch sanity check)
        (60,1),(60,1),(67,1),(67,1),(69,1),(69,1),(67,2),
        (65,1),(65,1),(64,1),(64,1),(62,1),(62,1),(60,2),
        (67,1),(67,1),(65,1),(65,1),(64,1),(64,1),(62,2),
        (67,1),(67,1),(65,1),(65,1),(64,1),(64,1),(62,2),
        (60,1),(60,1),(67,1),(67,1),(69,1),(69,1),(67,2),
        (65,1),(65,1),(64,1),(64,1),(62,1),(62,1),(60,2),
    ],
    'arpeggio': [                       # C and G arpeggios (ADSR shape test)
        (60,.5),(64,.5),(67,.5),(72,.5),
        (72,.5),(67,.5),(64,.5),(60,1.5),
        (55,.5),(59,.5),(62,.5),(67,.5),
        (67,.5),(62,.5),(59,.5),(55,1.5),
        (60,.5),(64,.5),(67,.5),(72,2),
    ],
}

# ── Shared state ──────────────────────────────────────────────────────────────

audio_buf = collections.deque()
running   = True
ser       = None

# ── Audio reader thread ───────────────────────────────────────────────────────

def audio_reader():
    while running:
        try:
            chunk = ser.read(BLOCK_SIZE * 2)
        except Exception:
            break
        audio_buf.extend(chunk)
        while len(audio_buf) > MAX_BYTES:
            audio_buf.popleft()
            audio_buf.popleft()   # drop in pairs to preserve byte alignment

def audio_callback(outdata, frames, time_info, status):
    needed = frames * 2
    if len(audio_buf) < needed:
        outdata[:] = 0
        return
    raw = bytearray(audio_buf.popleft() for _ in range(needed))
    outdata[:] = np.frombuffer(raw, dtype='>i2').reshape(-1, 1)

# ── Sequencer ─────────────────────────────────────────────────────────────────

def play_sequence(sequence, bpm: int, velocity: int, gate: float, loop: bool):
    beat = 60.0 / bpm

    while True:
        for note, beats in sequence:
            dur = beat * beats
            if note is not None:
                ser.write(bytes([0x90 | MIDI_CH, note, velocity]))
                print(f"  {note_name(note):4s}  (MIDI {note:3d})  {beats} beat{'s' if beats != 1 else ''}")
                time.sleep(dur * gate)
                ser.write(bytes([0x80 | MIDI_CH, note, 0]))
                time.sleep(dur * (1.0 - gate))
            else:
                print(f"  rest         {beats} beat{'s' if beats != 1 else ''}")
                time.sleep(dur)

        print("  ---")
        if not loop:
            break

# ── Main ──────────────────────────────────────────────────────────────────────

def main():
    global ser, running

    parser = argparse.ArgumentParser(description='VAMoS automated MIDI sequencer + audio monitor')
    parser.add_argument('port', nargs='?', default='/dev/ttyUSB1',
                        help='Serial port (default: /dev/ttyUSB1)')
    parser.add_argument('--sequence', choices=SEQUENCES.keys(), default='scale',
                        help='Note sequence to play (default: scale)')
    parser.add_argument('--bpm', type=int, default=90,
                        help='Tempo in BPM (default: 90)')
    parser.add_argument('--velocity', type=int, default=100,
                        help='MIDI velocity 1-127 (default: 100)')
    parser.add_argument('--gate', type=float, default=0.85,
                        help='Fraction of beat the note is held, 0.0-1.0 (default: 0.85)')
    parser.add_argument('--loop', action='store_true',
                        help='Loop the sequence indefinitely')
    args = parser.parse_args()

    print(f"Opening {args.port} at {BAUD_RATE} baud … ", end='', flush=True)
    try:
        ser = serial.Serial(args.port, BAUD_RATE, timeout=0.05)
        ser.reset_input_buffer()
        print("OK")
    except serial.SerialException as e:
        print(f"\nError: {e}"); sys.exit(1)

    threading.Thread(target=audio_reader, daemon=True).start()

    print(f"\n  sequence={args.sequence}  bpm={args.bpm}  "
          f"velocity={args.velocity}  gate={args.gate}  loop={args.loop}\n")

    try:
        with sd.OutputStream(samplerate=SAMPLE_RATE, channels=1,
                             dtype='int16', blocksize=BLOCK_SIZE,
                             callback=audio_callback):
            play_sequence(SEQUENCES[args.sequence], args.bpm,
                          args.velocity, args.gate, args.loop)
    except KeyboardInterrupt:
        pass

    running = False
    ser.close()
    print("Done.")


if __name__ == '__main__':
    main()
