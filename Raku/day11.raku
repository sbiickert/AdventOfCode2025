#!/usr/bin/env raku

use lib $*PROGRAM.sibling('lib');
use AOC::Util;
#use AOC::Geometry;
#use AOC::Grid;


class Device {
    has Str $.id is readonly;
    has Set $.outputs is readonly;

    method Str() {
        return "({$.id} -> {$.outputs.Str})"
    }

	# class method: construct from Str
	method from-str(::?CLASS:U $dev: Str $line) {
        my @parts = $line.split(": ");
        my $label = @parts[0].Str;
        my $output-set = @parts[1].Str.words.Set;
		$dev.new( id => $label, outputs => $output-set );
	}
}

sub MAIN(Str $type = 'test', $index = 0) {
    say "Advent of Code 2025, Day 11: Reactor";
    my $file = "../Input/day11_{ $type }.txt";
    my @input = read_grouped_input($file, $index);

    my @device-list = @input.map({ Device.from-str($_) });
    my Device %devices{Str} = @device-list.map({ .id => $_ });
    %devices{'out'} = Device.new(id => 'out', outputs => Set());

    my $p1 = solve-part-one(%devices);
    say "Part One: $p1";

    my $p2 = solve-part-two(@input);
    say "Part Two: $p2";
}

sub solve-part-one(%devices --> Int) {
    my Int %cache{Str} is default(0) = {};
    my $count = count-routes(from-label => 'you',
                             to-label => 'out', 
                             devices => %devices,
                             cache => %cache);
	return $count;
}

sub solve-part-two(@input --> Int) {
	
    return 2;
}

sub count-routes(Str :$from-label, Str :$to-label, 
                 Device :%devices, Int :%cache --> Int) { # rakudo does not support declaring the key type
    if %cache{$from-label} > 0 {
        return %cache{$from-label};
    }
    if $from-label eq $to-label { return 1; }

    my $count = 0;
    my $from-device = %devices{$from-label};
    for $from-device.outputs.keys -> $output {
        $count += count-routes(from-label => $output, to-label => $to-label,
                               devices => %devices, cache => %cache);
    }

    %cache{$from-device.id} = $count;
    return $count;
}