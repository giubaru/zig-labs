const std = @import("std");

const Account = @import("account.zig").Account;
const BankingError = @import("account.zig").BankingError;

pub fn main() !void {

    // new things that we don't have coming from Python
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const AccountList = std.ArrayList(Account);

    var ledger = AccountList.init(allocator);
    defer ledger.deinit();

    try ledger.append(Account.new("Incomes", 1000));
    try ledger.append(Account.new("Expenses", 0));

    std.debug.print("--- INITIAL STATE ---\n", .{});
    for (ledger.items) |account| {
        std.debug.print("Account: {s} | Amount: {d}\n", .{ account.name, account.amount });
    }

    // transfer logic
    const from = &ledger.items[0];
    const to = &ledger.items[1];

    const amount = 500; // 500 cents -> $5

    try from.transfer(to, amount);

    std.debug.print("--- STATE ---\n", .{});
    for (ledger.items) |account| {
        std.debug.print("Account: {s} | Amount: {d}\n", .{ account.name, account.amount });
    }

    from.transfer(to, 1000) catch |err| {
        if (err == BankingError.InsufficientFunds) {
            std.debug.print("NOK - Not enough funds\n", .{});
        }
    }; // catch

    std.debug.print("--- FINAL STATE ---\n", .{});
    for (ledger.items) |account| {
        std.debug.print("Account: {s} | Amount: {d}\n", .{ account.name, account.amount });
    }
}

test {
    std.testing.refAllDecls(@This()); // https://ziglang.org/documentation/master/std/#std.testing.refAllDecls
    // FIXME: @andrewkr - zig president said - https://github.com/ziglang/zig/issues/12838#issuecomment-1435150336
}
