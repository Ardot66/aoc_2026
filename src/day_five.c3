module aoc::five;
import std::io;
import std::collections::list;
import std::collections::set;
import std::core::string;

enum ButtonType {
	APPEND,
	MULTIPLY,
	DIVIDE,
	REPLACE,
	OCTAL,
	BACKSPACE,
}

struct Button {
	ButtonType type;

	// Button operands.
	char a;
	char b;
}

fn bool is_digit(char c) {
	return c >= '0' && c <= '9';
}

fn sz digit_value(char c) {
	return (sz)(c - '0');
}

fn char value_digit(sz i) {
	return '0' + (char)i;
}

fn void print_base(DString str, sz i, sz base) {
	str.clear();
	while(i > 0) {
		str.append_char(value_digit(i % base));
		i /= base;
	}
	str.reverse();
	if(str.len() == 0) {
		str.append_char('0');
	}
}

fn void Button.press(&self, DString time) {
	bool zero = time.len() == 1 && time[0] == '0';
	switch(self.type) {
		case APPEND:
			if(zero) {
				time.clear();
			}
			time.append_char(self.a);
		case MULTIPLY:
			if(zero) {
				break;;
			}
			sz i = time.str_view().to_int()!!;
			i *= digit_value(self.a);
			print_base(time, i, 10);
		case DIVIDE:
			if(zero) {
				break;;
			}
			sz i = time.str_view().to_int()!!;
			i /= digit_value(self.a);
			print_base(time, i, 10);
		case REPLACE:
			time.replace_char(self.a, self.b);
		case OCTAL:
			if(zero) {
				break;;
			}
			sz i = time.str_view().to_int()!!;
			print_base(time, i, 8);
		case BACKSPACE:
			if(zero) {
				break;
			}
			time.chop(time.len() - 1);
			if(time.len() == 0) {
				time.append_char('0');
			}
	}
}

fn void day_five() {
	char[] input = file::load(tmem, "src/day_five_input")!!;
	
	List{Button} buttons;
	buttons.tinit(16);

	sz button_start = 0;
	foreach(sz i, char c : input) {
		if(c == '[') {
			button_start = i + 1;
		} else if(c == ']') {
			char[] content = input[button_start..i - 1];
			
			if(is_digit(content[0])) {
				if(content.len == 1) {
					// [A]
					buttons.push({APPEND, content[0], 0});
				} else {
					// [A->B]
					buttons.push({REPLACE, content[0], content[3]});
				}
			}

			switch(content[0]) {
				case '*': buttons.push({MULTIPLY, content[1], 0});
				case '/': buttons.push({DIVIDE, content[1], 0});
				case 'o': buttons.push({OCTAL, 0, 0});
				case 'b': buttons.push({BACKSPACE, 0, 0});
			}
		}
	}

	DString time;
	time.tinit(256);

	HashSet{sz} times;
	times.tinit();

	for(sz x = 0; x < buttons.size; x++) {
		for(sz y = 0; y < buttons.size; y++) {
			for(sz z = 0; z < buttons.size; z++) {
				time.clear();
				time.append_char('0');

				buttons[x].press(time);
				buttons[y].press(time);
				buttons[z].press(time);

				times.add(time.str_view().to_int())!!;
			}
		}
	}

	sz total = 0;
	times.@each(; sz time_int) {
		total += time_int;
	};

	io::printn(total);

	times.clear();
	List{sz} to_explore;
	to_explore.tinit(64);

	times.add(0);
	to_explore.push(0);

	char[4] buf;

	while(try sz top = to_explore.pop()) {
		time.clear();
		print_base(time, top, 10);

		String copy = (String)buf[0..time.len() - 1];
		copy[..] = time.str_view()[..];

		foreach(Button button : buttons) {
			time.clear();
			time.append_string(copy);

			button.press(time); 
			if(time.len() > 4) {
				continue;
			}

			sz result = time.str_view().to_int()!!;
			if(times.contains(result)) {
				continue;
			} else {
				times.add(result);
				to_explore.push(result);
			}
		}
	}

	sz part_two_total;
	times.@each(; sz time_int) {
		part_two_total += time_int;
	};

	io::printn(part_two_total);
}