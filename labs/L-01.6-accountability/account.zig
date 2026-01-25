const std = @import("std");
const testing = std.testing;

pub const BankingError = error{InsufficientFunds}; // important make it public

pub const Account = struct { // important make it public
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
