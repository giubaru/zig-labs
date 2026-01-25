const std = @import("std");

pub fn main() !void {

    // new things that we don't have coming from Python
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const Account = struct {
        name: []const u8,

        // using cents to avoid floating point issues
        amount: i64,
        init_amount: i64,

        pub fn deposit(self: *@This(), amount: i64) void {
            self.amount += amount;
        }
    };

    const test_account = try allocator.create(Account);
    defer allocator.destroy(test_account); // if I we don't defer this, it will leak memory...

    test_account.* = .{ // it's a pointer, that's why the weird syntax
        .name = "Test Account",
        .amount = 1000,
        .init_amount = 1000,
    };

    std.debug.print("Before - Account: {s} | Total Amount: {d}\n", .{ test_account.name, test_account.amount });

    test_account.deposit(500);

    std.debug.print("After  - Account: {s} | Total Amount: {d}\n", .{ test_account.name, test_account.amount });
}
