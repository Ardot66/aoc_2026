module aoc::two;
import std::io;
import std::math;

enum Waypoint {
	R,
	O,
	Y,
	G,
	B,
	V,
}

fn Waypoint waypoint_from_char(char c) {
	switch(c) {
		case 'r': return R;
		case 'o': return O;
		case 'y': return Y;
		case 'g': return G;
		case 'b': return B;
		case 'v': return V;
		default: unreachable();
	}
}

fn sz distance_to(Waypoint current, Waypoint next) {
	sz difference = (sz)next - (sz)current;
	io::printn(difference);
	if(difference <= 0) {
		return 6 + difference;
	}
	return difference;
}

char[] input = $embed("day_two_input");

fn void day_two() {
	Waypoint current = R;

	sz distance = 0;
	sz steps = 0;
	foreach(char character : input) {
		if(character == '\n') {
			break;
		}

		Waypoint next = waypoint_from_char(character);
		distance += distance_to(current, next);
		current = next;
		steps += 1;
	}

	io::printfn("Traveled distance: %s", distance);

	// Maybe not the intended solution...
	sz longest_distance = steps * 6 - 5;
	io::printfn("Longest distance: %s", longest_distance);
}