module aoc::one;
import std::io;
import std::collections::map;
import std::sort;

char[] input = $embed("day_one_input");

fn uint char_value(char c) {
	return (uint)(c - '0');
}

struct Pair {
	uint id;
	uint count;
}

fn void day_one()
{
	HashMap{uint, uint} map;
	map.init(mem, 128);

	for(sz i = 0; i < input.len; i += 4) {
		uint num;
		num += char_value(input[i]) * 100;
		num += char_value(input[i + 1]) * 10;
		num += char_value(input[i + 2]);

		uint*? count = &map[num];
		if(try count) {
			*count += 1;
		} else {
			map[num] = 1;
		}
	}

	Pair[] values = mem::talloc_array(Pair, map.count);

	HashMapIterator{uint, uint} iter = map.iter();
	foreach(sz i, Entry{uint, uint} entry : iter) {
		values[i] = {entry.key, entry.value};
	}

	sort::quicksort(values, fn sz(Pair* a, Pair* b, void* data) {
		return (sz)b.count - a.count;
	}, null);

	uint most_common = values[0].id * values[1].id * values[2].id;
	io::printfn("Most common: %s", most_common);

	uint least_common = values[^1].id * values[^2].id * values[^3].id;
	io::printfn("Least common: %s", least_common);
}
