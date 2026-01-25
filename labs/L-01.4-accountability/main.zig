const std = @import("std");
const testing = std.testing;

const BankingError = error{InsufficientFunds};

const Account = struct {
    name: []const u8,

    // using cents to avoid floating point issues
    amount: i64,
    init_amount: i64,

    pub fn new(name: []const u8, amount: i64) @This() {
        return Account{
            .name = name,
            .amount = amount,
            .init_amount = amount,
        };
    }

    pub fn deposit(self: *@This(), amount: i64) void {
        self.amount += amount;
    }

    pub fn withdraw(self: *@This(), amount: i64) !void {
        if (self.amount < amount) {
            return BankingError.InsufficientFunds;
        }
        self.amount -= amount;
    }

    pub fn transfer(self: *@This(), to: *@This(), amount: i64) !void {
        try self.withdraw(amount);
        to.deposit(amount);
    }

    test "deposit increase amount" {
        var account = Account.new("Check Account", 2000);
        account.deposit(555);
        try testing.expectEqual(@as(i32, 2555), account.amount);
    }

    test "withdraw decrease amount" {
        var account = Account.new("Check Account", 2000);
        try account.withdraw(1000);
        try testing.expectEqual(@as(i32, 1000), account.amount);
    }
};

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

test "basic transfer success" {
    var account_1 = Account.new("Check Account", 10000);
    var account_2 = Account.new("Investments", 0);

    try account_1.transfer(&account_2, 3000);

    try testing.expectEqual(@as(i32, 7000), account_1.amount);
    try testing.expectEqual(@as(i32, 3000), account_2.amount);
}

test "basic transfer exception" {
    var account_1 = Account.new("Check Account", 10000);
    var account_2 = Account.new("Investments", 0);

    const result = account_1.transfer(&account_2, 20000);

    try testing.expectError(BankingError.InsufficientFunds, result);
}
