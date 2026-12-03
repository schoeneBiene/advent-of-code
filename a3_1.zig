// You can edit this code!
// Click into the editor and start typing.
const std = @import("std");
const builtin = @import("builtin");

pub const Kind = enum {
    ground, tree,
    
    pub fn from_char(char: u8) Kind {
        return switch(char) {
            '.' => .ground,
            '#' => .tree,
            else => @panic("invalid input"),
        };
    }
};

pub fn main(init: std.process.Init) !void {
    var reader = std.Io.Reader.fixed("");

    var map: std.ArrayList(std.ArrayList(Kind)) = .empty;

    defer map.deinit(init.gpa);
    defer {
        for(map.items) |*item| {
            item.deinit(init.gpa);
        }
    }
    
    while(try reader.takeDelimiter('\n')) |line| {
        var line_map: std.ArrayList(Kind) = .empty;
        
        for(line) |char| {
            const kind = Kind.from_char(char);
            try line_map.append(init.gpa, kind);
        }
        
        try map.append(init.gpa, line_map);
    }
    
    
    var count: u64 = 0;
    for(map.items, 0..) |line, line_idx| {
        for(line.items, 0..) |kind, i| {
            if(kind == .tree and i < line.items.len) {
                for(line.items[i+1..],1..) |kind2, offset| {
                    if(kind2 == .tree and line_idx+offset < map.items.len) {
                        const offset_line = map.items[line_idx+offset];
                        if(offset_line.items[i] == .tree and offset_line.items[i+offset] == .tree) {
                            count += 1;
                        }
                    }
                }
            }
        }  
    }
    
    std.debug.print("{d}", .{count});
}
