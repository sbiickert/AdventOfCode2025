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

    my Device %devices1{Str} = parse-devices(read_grouped_input($file, 0));
    my $p1 = solve-part-one(%devices1);
    say "Part One: the number of routes from you to out is $p1";

    my Device %devices2{Str} = %devices1;
    %devices2 = parse-devices(read_grouped_input($file, 1)) if $type eq 'test';
    my $p2 = solve-part-two(%devices2);
    say "Part Two: the number of routes from svr to out thru fft and dac is $p2";
}

sub parse-devices(@input) {
    my @device-list = @input.map({ Device.from-str($_) });
    my Device %devices{Str} = @device-list.map({ .id => $_ });
    %devices{'out'} = Device.new(id => 'out', outputs => Set());
    return %devices;
}

sub solve-part-one(%devices --> Int) {
	return count-routes-simple('you', 'out', %devices);
}

sub solve-part-two(%devices --> Int) {
    my $result = 0;

	my $dac-to-fft = count-routes-simple('dac', 'fft', %devices);

    if $dac-to-fft > 0 {
        # svr --> dac --> fft --> out
        my $svr-to-dac = count-routes-simple('svr', 'dac', %devices);
        my $fft-to-out = count-routes-simple('fft', 'out', %devices);
        $result = $svr-to-dac * $dac-to-fft * $fft-to-out;
    }
    else {
        # svr --> fft --> dac --> out
        my $svr-to-fft = count-routes-simple('svr', 'fft', %devices);
        my $fft-to-dac = count-routes-simple('fft', 'dac', %devices);
        my $dac-to-out = count-routes-simple('dac', 'out', %devices);
        $result = $svr-to-fft * $fft-to-dac * $dac-to-out;
    }

    return $result;
}

sub count-routes-simple(Str $from-label, Str $to-label, Device %devices --> Int) {
    my Int %cache{Str} is default(-1) = {};
    my $count = count-routes(from-label => $from-label,
                             to-label => $to-label, 
                             devices => %devices,
                             cache => %cache);
	return $count;
}

sub count-routes(Str :$from-label, Str :$to-label, 
                 Device :%devices, Int :%cache --> Int) { # rakudo does not support declaring the key type
    if %cache{$from-label} >= 0 {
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