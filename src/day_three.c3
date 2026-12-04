module aoc::three;
import std::io;
import std::collections::list;

struct Strip (Printable) {
	ulong[<4>] s;
}

fn sz? Strip.to_format(&self, Formatter* f) @dynamic {
	sz len = 0;
	for(sz i = 0; i < self.s.len; i++) {
		len += f.printf("%064b ", self.s[i])!;
	}
	
	return len;
}

struct StripIndex {
	sz q;
	sz r;
}

fn StripIndex strip_index(sz index) {
	return {
		.q = index / bitsizeof(ulong),
		.r = index % bitsizeof(ulong),
	};
}

fn void Strip.set_bit(&self, sz index) {
	StripIndex i = strip_index(index);
	self.s[i.q] |= (ulong)0x1 << i.r;
}

fn void Strip.unset_bit(&self, sz index) {
	StripIndex i = strip_index(index);
	self.s[i.q] &= ~((ulong)0x1 << i.r);
}

fn bool Strip.get_bit(&self, sz index) {
	StripIndex i = strip_index(index);
	return (bool)(self.s[i.q] & (ulong)0x1 << i.r);
}

fn Strip Strip.shift_left(self, sz amount) {
	StripIndex i = strip_index(amount);
	for(sz x = 0; x < self.s.len; x++) {
		if(x > i.q && i.r != 0) {
			ulong overflow = self.s[x] << (bitsizeof(ulong) - i.r);
			self.s[x - 1 - i.q] |= overflow;
		}

		if(x + i.q >= self.s.len) {
			self.s[x] = 0;
			continue;
		} else {
			self.s[x] = self.s[x + i.q];
		}

		self.s[x] >>= i.r;
	}
	return self;
}

fn void solve_one() {
	char[] input = file::load(tmem, "src/day_three_input")!!;

	sz width;
	while(input[width] != '\n') width += 1;

	// width + 1 because of newlines.
	sz height = input.len / (width + 1);

	assert(width < bitsizeof(Strip));
	assert(height < bitsizeof(Strip));
	
	Strip[] rows = alloc::new_array(tmem, Strip, height);
	Strip[] cols = alloc::new_array(tmem, Strip, width);

	{
		sz row = 0;
		sz col = 0;
		foreach(char c : input) {
			if(c == '\n') {
				col = 0;
				row += 1;
				continue;
			}

			if(c == '#') {
				rows[row].set_bit(col);
				cols[col].set_bit(row);
			}

			col += 1;	
		}
	}

	sz squares;
	foreach(sz y, Strip* &row : rows) {
		for(sz x = 0; x < width; x++) {
			Strip* col = &cols[x];

			bool tree = row.get_bit(x);

			if(!tree) {
				continue;
			}

			row.unset_bit(x);
			col.unset_bit(y);

			Strip intersection = {row.shift_left(x).s & col.shift_left(y).s};

			sz intersection_index;
			for(sz i = 0; i < intersection.s.len; i++) {
				intersection_index = i * bitsizeof(ulong);

				ulong segment = intersection.s[i];
				while(true) {
					int zeros = segment.ctz();
					if(zeros == bitsizeof(ulong)) {
						break;
					}
					
					intersection_index += zeros;
					if(rows[intersection_index + y].get_bit(intersection_index + x)) {
						squares += 1;
					}

					intersection_index += 1;

					// Special case is too much to shift by.
					if(zeros == bitsizeof(ulong) - 1) {
						break;
					}
					segment >>= zeros + 1;
				}
			}

		}
	}

	io::printfn("Non-rotated squares: %s", squares);
}

alias Unit = int;
alias Pos = Unit[<2>];

fn int dists(Pos a, Pos b) {
	Pos dist = a - b;
	return dist.x * dist.x + dist.y * dist.y;
}

fn bool form_square(Pos[4] points) {
	Unit[3] distances = {
		dists(points[0], points[1]), 
		dists(points[0], points[2]),
		dists(points[0], points[3]),
	};

	Pos a1, a2, opp;
	Unit side;
	if(distances[0] == distances[1]) {
		a1 = points[1];
		a2 = points[2];
		opp = points[3];
		side = distances[0];
	} else if(distances[0] == distances[2]) {
		a1 = points[1];
		a2 = points[3];
		opp = points[2];
		side = distances[0];
	} else if(distances[1] == distances[2]) {
		a1 = points[2];
		a2 = points[3];
		opp = points[1];
		side = distances[1];
	} else {
		return false;
	}

	if(dists(a1, opp) != side || dists(a2, opp) != side || dists(a1, a2) != dists(points[0], opp)) {
		return false;
	}

	return true;
}

fn void solve_two() {
	char[] input = file::load(tmem, "src/day_three_input")!!;

	List{Pos} trees;
	trees.tinit();

	Pos pos;
	foreach(char c : input) {
		if(c == '\n') {
			pos.x = 0;
			pos.y += 1;
			continue;
		}

		if(c == '#') {
			trees.push(pos);
		}

		pos.x += 1;
	}

	sz squares = 0;
	for(sz x = 0; x < trees.size; x++) {
		Pos t1 = trees[x];

		for(sz y = x + 1; y < trees.size; y++) {
			Pos t2 = trees[y];

			for(sz z = y + 1; z < trees.size; z++) {
				Pos t3 = trees[z];

				for(sz w = z + 1; w < trees.size; w++) {
					Pos t4 = trees[w];
					
					if(form_square({t1, t2, t3, t4})) {
						squares += 1;
					}
				}
			}
		}

		io::printfn("Done %s out of %s", x, trees.size);
	}

	io::printfn("Rotated squares: %s", squares);
}

fn void day_three() {
	solve_one();
	solve_two();
}
