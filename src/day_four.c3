module aoc::four;
import std::io;

alias Color = int;

const Color[256] COLOR_MAP = {
	[0..255] = 0,
	['r'] = 1,
	['o'] = 2,
	['y'] = 3,
	['g'] = 4,
	['b'] = 5,
	['v'] = 6,
};

fn sz barcode_instructions(Color[] barcode) => @pool() {
	Color[] instruction_buf = mem::talloc_array(Color, barcode.len);

	for OUTER: (sz x = 1; x < barcode.len; x++) {
		Color[]	instructions = instruction_buf[0..x - 1];
		// A color of zero is considered ?.
		instructions[..] = {};

		for(sz y = 0, sz i = 0; y < barcode.len; y++) {
			Color color = barcode[y];
			if(color) {
				Color* instruction = &instructions[i];

				if(!*instruction) {
					*instruction = color;
				} else if(*instruction != color) {
					// In this case, the instructions collide, so there is no possibility that the printer
					// can work with x number of instructions.
					continue OUTER;
				}
			}

			i += 1;
			if(i >= instructions.len) {
				i -= instructions.len;
			}
		}

		return x;
	}

	unreachable();
}

fn void day_four() {
	char[] input = file::load(tmem, "src/day_four_input")!!;

	Color[16] code_buf;

	sz code_index = 0;
	sz total = 0;
	foreach(char c : input) {
		if(c == '\n') {
			total += barcode_instructions(code_buf[0..code_index - 1]);
			code_index = 0;
		}

		code_buf[code_index] = COLOR_MAP[c];
		code_index += 1;
	}

	io::printfn("Individual total: %s", total);

	Color[] giant_barcode = mem::talloc_array(Color, input.len);
	sz giant_len = 0;
	foreach(char c : input) {
		if(c == '\n') {
			continue;
		}

		giant_barcode[giant_len] = COLOR_MAP[c];
		giant_len += 1;
	}

	sz giant_total = barcode_instructions(giant_barcode[0..giant_len - 1]);
	io::printfn("Giant total: %s", giant_total);
}