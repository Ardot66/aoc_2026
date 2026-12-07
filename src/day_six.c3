module aoc::six;
import std::io;
import std::math;

import std::collections::deque;

enum ParseState {
	LIGHT,
	CONNECTED,
}

alias Pos = sz[<2>];

// Lots of data stored here, all of it is needed at one point or another.
struct Light {
	Light*[4] connections;
	sz connection_count;
	bool[4] oriented;
	sz oriented_count;
	sz edge;
	sz index;

	Pos position;
}

fn void connect(Light* a, Light* b) {
	a.connections[a.connection_count] = b;
	b.connections[b.connection_count] = a;

	a.connection_count += 1;
	b.connection_count += 1;
}

fn sz? connection_index(Light* light, Light* connected) {
	for(sz i = 0; i < light.connections.len; i++) {
		if(light.connections[i] == connected) {
			return i;
		}
	}

	return NOT_FOUND~;
}

fn void orient_lights(Light* a, Light* b, sz direction) {
	if(a.oriented[direction]) {
		return;
	}

	sz opposite = (direction + 2) % 4;

	sz old_index_a = connection_index(a, b)!!;
	a.connections[old_index_a] = a.connections[direction];
	a.connections[direction] = b;

	sz old_index_b = connection_index(b, a)!!;
	b.connections[old_index_b] = b.connections[opposite];
	b.connections[opposite] = a;

	a.oriented[direction] = true;
	b.oriented[opposite] = true;

	a.oriented_count += 1;
	b.oriented_count += 1;

	b.position = a.position;

	switch(direction) {
		case 0: b.position.x += 1;
		case 1: b.position.y += 1;
		case 2: b.position.x -= 1;
		case 3: b.position.y -= 1;
	}
}

fn Light* last_unoriented_connection(Light* light, sz* direction) {
	for(sz i = 0; i < light.connections.len; i++) {
		if(light.oriented[i] || !light.connections[i]) {
			continue;
		}

		if(light.connection_count == 3) {
			*direction = (light.edge + 1) % 4;
		} else {
			*direction = i;
		}

		return light.connections[i];
	}
	
	unreachable();
}

fn Pos rotate(Pos origin, Pos position, sz times) {
	Pos relative = position - origin; 

	for(sz i = 0; i < times; i++) {
		relative = {relative.y, - relative.x};
	}

	return relative + origin;
}

fn sz positions_equal(Pos[3] a, Pos[3] b) {
	sz equal;
	for(sz i = 0; i < a.len; i++) {
		if(a[i] == b[i]) {
			equal += 1;
		}
	}
	return equal;
}

fn void day_six() {
	char[] input = file::load(tmem, "src/day_six_input")!!;

	Light[] lights = alloc::new_array(tmem, Light, 3000);

	ParseState state = LIGHT;
	sz start = 0;

	Light* light_a;
	// Parse the input and fill up the light array.
	sz light_count = 0;
	foreach(sz i, char c : input) {
		switch(state) {
			case LIGHT:
				if(c == '-') {
					sz index = ((String)input[start..i - 1]).to_int()!!;
					light_a = &lights[index];
					light_a.index = index;

					state = CONNECTED;
					start = i + 1;
				}
			case CONNECTED:
				if(c == ',' || c == '\n') {
					sz index = ((String)input[start..i - 1]).to_int()!!;
					Light* light_b = &lights[index];
					light_b.index = index;
					
					// Track the light count to determine the grid's size later.
					if(light_a.connection_count == 0) {
						light_count += 1;	
					}

					if(light_b.connection_count == 0) {
						light_count += 1;	
					}

					connect(light_a, light_b);

					start = i + 1;
					if(c == '\n') {
						state = LIGHT;
					}
				}
		}
	}

	// Assume this light is the top-left corner. It could be any corner, but we have no way to orient the grid correctly yet.
	Light* corner;
	foreach(Light* &light : lights) {
		if(light.connection_count == 2) {
			corner = light;
			break;
		}
	}
	
	// Queue of lights to fully orient.
	Deque{Light*} to_orient;
	to_orient.tinit(128);

	// First orient all lights along the edge.
	sz direction = 0;
	Light* previous = corner;
	Light* current = corner.connections[0];
	while(current != corner) {
		Light* next;
		for(sz i = 0; i < current.connection_count; i++) {
			Light* connected = current.connections[i];
			if(connected == previous || connected.connection_count == 4) {
				continue;
			}

			next = connected;
			break;
		}

		orient_lights(previous, current, direction);
		if(current.connection_count == 2) {
			direction = (direction + 1) % 4;
		} else {
			to_orient.push(current);
			current.edge = direction;
		}

		previous = current;
		current = next;
	}

	orient_lights(previous, current, direction);

	// Orient all lights on the inside of the grid. Because they are queued, lights will be handled in a spiral that moves toward the center.
	while(try Light* light = to_orient.pop_first()) {
		// Special case for the center light.
		if(light.oriented_count == 4) {
			continue;
		}

		// Handles "inner corner" lights that aren't trivial to orient.
		// Works by finding which of the connected lights is adjacent to a light with a known position.
		if(light.connection_count == 4 && light.oriented_count == 2) {
			sz corner_direction;
			for(sz i = 0; i < light.connections.len; i++) {
				if(light.oriented[i] && light.oriented[(i + 1) % 4]) {
					corner_direction = i;
				}
			}

			Light* adjacent = light.connections[corner_direction].connections[(corner_direction + 3) % 4];

			for(sz i = 0; i < 2; i++) {
				Light* check = light.connections[(i + corner_direction + 2) % 4];
				if(try connection_index(check, adjacent)) {
					orient_lights(light, check, (corner_direction + 3) % 4);
				}
			}
		}

		// Lights with only one connection left to orient are handled here.
		sz unoriented_direction;
		Light* unoriented = last_unoriented_connection(light, &unoriented_direction);
		orient_lights(light, unoriented, unoriented_direction);
		to_orient.push(unoriented);
	}

	sz grid_size = (sz)math::sqrt(light_count);
	sz grid_middle = grid_size / 2;

	// Locate the center of the grid.
	current = corner;
	for(sz i = 0; i < grid_middle; i++) {
		current = current.connections[0];
		current = current.connections[1];
	}

	io::printfn("Center index: %s", current.index);

	Pos[3] real_positions = {
		{47, 30},
		{29, 59},
		{56, 35},
	};

	Pos[3] grid_positions = {
		lights[1].position,
		lights[2].position,
		lights[3].position,
	};

	// Perform transformations on the real positions until they match the grid positions.
	Pos offset = grid_positions[0] - real_positions[0];

	foreach(Pos* &pos : real_positions) {
		*pos += offset;
	}

	sz rotations;
	for(; rotations < 4; rotations++) {
		if(positions_equal(real_positions, grid_positions) >= 2) {
			break;
		}

		foreach(Pos* &pos : real_positions) {
			*pos = rotate(grid_positions[0], *pos, 1);
		}
	}

	// My case didn't require reflection handling, so I'm not bothering to handle it.

	// Performing the reverse transformations on the position of the target light to get its real position.
	io::printfn("Light 2026 position: %s", rotate(grid_positions[0], lights[2026].position, 4 - rotations) - offset);
}