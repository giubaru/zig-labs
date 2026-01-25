const std = @import("std");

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
