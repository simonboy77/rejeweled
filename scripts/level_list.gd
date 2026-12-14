# NOTE: this script is a Project Global
extends Node

var basic = LevelUtil.pack_entry(Globals.BLOCK_RANDOM,  0, 0)
var empty = LevelUtil.pack_entry(Globals.BLOCK_EMPTY,   0, 0)
var gap   = LevelUtil.pack_entry(Globals.BLOCK_GAP,     0, 0)

var rainb = LevelUtil.pack_entry(Globals.BLOCK_RAINBOW, 0, 0)
var saw   = LevelUtil.pack_entry(Globals.BLOCK_SAW,     0, 0)
var bomb  = LevelUtil.pack_entry(Globals.BLOCK_BOMB,    0, 0)
var star  = LevelUtil.pack_entry(Globals.BLOCK_STAR,    0, 0)

var levels = [
	Level.new(4, 4, PackedInt32Array([
		basic, basic, basic, basic,
		basic, basic, basic, basic,
		basic, basic, basic, basic,
		basic, basic, basic, basic,
	]), 100),
	
	Level.new(4, 5, PackedInt32Array([
		basic, basic, basic, basic,
		basic, gap,   gap,   basic,
		basic, gap,   gap,   basic,
		basic, basic, basic, basic,
		basic, basic, basic, basic
	]), 100),
	
	Level.new(5, 7, PackedInt32Array([
		empty, empty, empty, empty, gap,
		empty, gap,   gap,   gap,   empty,
		empty, empty, empty, empty, empty,
		empty, gap,   gap,   gap,   empty,
		empty, gap,   empty, gap,   empty,
		empty, gap,   empty, empty, empty,
		empty, gap,   gap,   gap,   empty,
	]), 100),
	
	Level.new(6, 6, PackedInt32Array([
		basic, basic, basic, basic, basic, basic,
		basic, basic, basic, basic, basic, basic,
		basic, basic, basic, basic, basic, basic,
		basic, basic, basic, basic, basic, basic,
		basic, basic, basic, basic, basic, basic,
		basic, basic, basic, basic, basic, basic,
	]), 100, 20, Globals.Limit.MOVES),
	
	Level.new(6, 6, PackedInt32Array([
		basic, basic, basic, basic, basic, basic,
		basic, basic, basic, basic, basic, basic,
		basic, basic, basic, basic, basic, basic,
		basic, basic, basic, basic, basic, basic,
		basic, basic, basic, basic, basic, basic,
		basic, basic, basic, basic, basic, basic,
	]), 100, 30, Globals.Limit.TIME),
	
	Level.new(8, 8, PackedInt32Array([
		gap,   gap,   gap,   gap,   gap,   gap,   gap,   empty,
		empty, empty, empty, empty, empty, empty, gap,   empty,
		empty, gap,   gap,   gap,   gap,   empty, gap,   empty,
		empty, gap,   empty, empty, gap,   empty, gap,   empty,
		empty, gap,   empty, gap,   gap,   empty, gap,   empty,
		empty, gap,   empty, empty, empty, empty, gap,   empty,
		empty, gap,   gap,   gap,   gap,   gap,   gap,   empty,
		empty, empty, empty, empty, empty, empty, empty, empty
	]), 100),
	
	Level.new(8, 8, PackedInt32Array([
		empty, gap,   gap,   gap,   gap,   gap,   gap,   empty,
		empty, gap,   empty, empty, empty, empty, gap,   empty,
		empty, empty, empty, empty, empty, empty, empty, empty,
		empty, gap,   empty, empty, empty, empty, gap,   empty,
		empty, gap,   empty, empty, empty, empty, gap,   empty,
		empty, gap,   empty, gap,   gap,   empty, gap,   empty,
		empty, gap,   empty, gap,   gap,   empty, gap,   empty,
		empty, empty, empty, gap,   gap,   empty, empty, empty
	]), 100),
	
	Level.new(8, 8, PackedInt32Array([
		basic, gap,   gap,   gap,   gap,   gap,   gap,   basic,
		basic, gap,   basic, basic, basic, basic, gap,   basic,
		basic, basic, basic, basic, basic, basic, basic, basic,
		basic, gap,   basic, basic, basic, basic, gap,   basic,
		basic, gap,   basic, basic, basic, basic, gap,   basic,
		basic, gap,   basic, gap,   gap,   basic, gap,   basic,
		basic, gap,   basic, gap,   gap,   basic, gap,   basic,
		basic, basic, basic, gap,   gap,   basic, basic, basic
	]), 100),
	
	Level.new(8, 8, PackedInt32Array([
		saw,   basic, basic, basic, basic, basic, basic, saw,
		saw,   saw,   basic, basic, basic, basic, saw,   basic,
		basic, basic, saw,   basic, basic, saw,   basic, basic,
		basic, basic, basic, saw,   saw,   basic, basic, basic,
		basic, basic, basic, basic, basic, basic, basic, basic,
		basic, basic, basic, saw,   basic, saw,   basic, basic,
		basic, basic, saw,   basic, basic, basic, saw,   basic,
		saw,   basic, basic, basic, basic, basic, basic, saw,
	]), 100),
	
	Level.new(8, 8, PackedInt32Array([
		basic, basic, basic, basic, basic, basic, basic, basic,
		basic, basic, basic, basic, basic, basic, basic, basic,
		basic, basic, basic, basic, basic, basic, basic, basic,
		basic, basic, basic, basic, basic, basic, basic, basic,
		basic, basic, basic, basic, basic, basic, basic, basic,
		basic, basic, basic, basic, basic, basic, basic, basic,
		basic, basic, basic, basic, basic, basic, basic, basic,
		basic, basic, basic, basic, basic, basic, basic, basic,
	]), 100),
	
	Level.new(8, 8, PackedInt32Array([
		basic, basic, basic, basic, basic, basic, basic, basic,
		basic, basic, bomb,  rainb, basic, basic, basic, basic,
		basic, basic, bomb,  star,  saw,   saw,   basic, basic,
		basic, basic, basic, star,  basic, basic, basic, basic,
		basic, basic, basic, basic, basic, basic, basic, basic,
		basic, star,  basic, basic, basic, basic, basic, basic,
		basic, bomb,  basic, basic, basic, saw,   bomb,  basic,
		basic, basic, basic, basic, basic, basic, basic, saw,
	]), 100),
	
	Level.new(2, 3, PackedInt32Array([
		basic, basic,
		basic, basic,
		basic, basic,
	]), 100),
	
	Level.new(7, 7, PackedInt32Array([
		basic, basic, basic, basic, basic, basic, basic,
		basic, basic, basic, basic, basic, basic, basic,
		basic, basic, saw,   saw,   saw,   basic, basic,
		basic, basic, saw,   bomb,  saw,   basic, basic,
		basic, basic, saw,   saw,   saw,   basic, basic,
		basic, basic, basic, basic, basic, basic, basic,
		basic, basic, basic, basic, basic, basic, basic,
	]), 100),
	
	Level.new(1, 8, PackedInt32Array([
		empty,
		empty,
		empty,
		empty,
		empty,
		empty,
		empty,
		empty,
	]), 100),
]
