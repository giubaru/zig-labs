const std = @import("std");

const Account = @import("account.zig").Account;
const BankingError = @import("account.zig").BankingError;
const Ledger = @import("ledger.zig").Ledger;
const AccountType = @import("account.zig").AccountType;

pub fn main() !void {

    // new things that we don't have coming from Python
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var ledger = Ledger.init(allocator);
    defer ledger.deinit();

    try ledger.addAccount("Cash", AccountType.Asset, 31000);
    try ledger.addAccount("Expenses", AccountType.Expense, 2000);

    var it = ledger.accounts.valueIterator(); // TODO: check this out
    while (it.next()) |account| {
        std.debug.print("Account: {s} - Amount: {d}\n", .{ account.name, account.amount });
    }
}

test {
    std.testing.refAllDecls(@This()); // https://ziglang.org/documentation/master/std/#std.testing.refAllDecls
    // FIXME: @andrewkr - zig president said - https://github.com/ziglang/zig/issues/12838#issuecomment-1435150336
}
