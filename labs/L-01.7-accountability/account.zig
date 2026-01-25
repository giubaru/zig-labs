const std = @import("std");
const testing = std.testing;

pub const AccountType = enum {
    Asset,
    Liability,
    Equity,
    Revenue,
    Expense,
};

pub const BankingError = error{InsufficientFunds}; // important make it public

pub const Account = struct { // important make it public
    id: u64,
    name: []const u8,
    account_type: AccountType,

    // using cents to avoid floating point issues
    amount: u64,
    init_amount: u64,

    const Self = @This();

    pub fn init(id: u64, name: []const u8, account_type: AccountType, amount: u64) Self {
        return .{
            .id = id,
            .name = name,
            .account_type = account_type,
            .amount = amount,
            .init_amount = amount,
        };
    }

    pub fn deposit(self: *Self, amount: i64) void {
        self.amount += amount;
    }

    pub fn withdraw(self: *Self, amount: i64) !void {
        if (self.amount < amount) {
            return BankingError.InsufficientFunds;
        }
        self.amount -= amount;
    }

    pub fn transfer(self: *Self, to: *Self, amount: i64) !void {
        try self.withdraw(amount);
        to.deposit(amount);
    }

    test "deposit increase amount" {
        var account = Account.init(1, "Check Account", 2000);
        account.deposit(555);
        try testing.expectEqual(@as(i32, 2555), account.amount);
    }

    test "withdraw decrease amount" {
        var account = Account.init(1, "Check Account", 2000);
        try account.withdraw(1000);
        try testing.expectEqual(@as(i32, 1000), account.amount);
    }
};

test "basic transfer success" {
    var account_1 = Account.init(1, "Check Account", 10000);
    var account_2 = Account.init(2, "Investments", 0);

    try account_1.transfer(&account_2, 3000);

    try testing.expectEqual(@as(i32, 7000), account_1.amount);
    try testing.expectEqual(@as(i32, 3000), account_2.amount);
}

test "basic transfer exception" {
    var account_1 = Account.init(1, "Check Account", 10000);
    var account_2 = Account.init(2, "Investments", 0);

    const result = account_1.transfer(&account_2, 20000);

    try testing.expectError(BankingError.InsufficientFunds, result);
}
