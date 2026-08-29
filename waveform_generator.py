import math

# --- Configuration ---
NUM_SAMPLES = 1024  # Number of addresses (10-bit address)
NUM_WAVES = 4
BIT_DEPTH = 16  # 16-bit audio resolution
MAX_POSITIVE = (2 ** (BIT_DEPTH - 1)) - 1  # 32767
MAX_NEGATIVE = -(2 ** (BIT_DEPTH - 1))     # -32768
FILENAME = "data/waveforms/wavetable_16bit.coe"


def waveform_function(i: int, wave: int) -> float:
    if wave == 0:
        return sine_function(i)
    elif wave == 1:
        return triangle_function(i)
    elif wave == 2:
        return saw_function(i)
    else:
        return square_function(i)


def sine_function(i: int) -> float:
    return math.sin(2 * math.pi * i / NUM_SAMPLES)


def saw_function(i: int) -> float:
    return -1.0 + 2 * i / NUM_SAMPLES


def square_function(i: int) -> float:
    return 1.0 if i < NUM_SAMPLES / 2 else -1.0


def triangle_function(i: int) -> float:
    return (
        -1.0 + 4 * i / NUM_SAMPLES if i < NUM_SAMPLES / 2 else 3.0 - 4 * i / NUM_SAMPLES
    )


def generate_coe():
    waveform_data = []

    # 1. Generate and scale the waveform
    for wave in range(NUM_WAVES):
        for i in range(NUM_SAMPLES):
            # Generate wave between -1.0 and 1.0
            wave_step = waveform_function(i, wave)

            # Scale to signed 16-bit two's complement range: -32768 to 32767
            scaled_val = int(round(wave_step * MAX_POSITIVE))

            # Clamp to guard against floating-point overshoot
            scaled_val = max(MAX_NEGATIVE, min(MAX_POSITIVE, scaled_val))
            waveform_data.append(scaled_val)

    # 2. Write to the .coe file
    with open(FILENAME, "w") as file:
        file.write("memory_initialization_radix=16;\n")
        file.write("memory_initialization_vector=\n")

        for i, val in enumerate(waveform_data):
            # Format as 4-character uppercase hex using two's complement bit pattern
            hex_str = f"{val & 0xFFFF:04X}"

            # The last element must end with a semicolon, others with a comma
            if i == NUM_WAVES * NUM_SAMPLES - 1:
                file.write(f"{hex_str};\n")
            else:
                # Grouping 8 values per line makes the text file easier to read
                separator = ",\n" if (i + 1) % 8 == 0 else ", "
                file.write(f"{hex_str}{separator}")

    print(f"Success: Wrote {NUM_WAVES * NUM_SAMPLES} samples to {FILENAME}")


if __name__ == "__main__":
    generate_coe()
