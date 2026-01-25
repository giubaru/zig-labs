const std = @import("std");
const account = @import("account.zig");
const transaction = @import("transaction.zig");

pub const Ledger = struct {
    allocator: std.mem.Allocator,
    accounts: std.AutoHashMap(u64, account.Account),
    history: std.ArrayList(transaction.Transaction),
    next_account_id: u64,
    next_trans_id: u64,

    const Self = @This();

    pub fn init(allocator: std.mem.Allocator) Self {
        return .{
            .allocator = allocator,
            .accounts = std.AutoHashMap(u64, account.Account).init(allocator),
            .history = std.ArrayList(transaction.Transaction).init(allocator),
            .next_account_id = 1,
            .next_trans_id = 1,
        };
    }

    pub fn deinit(self: *Self) void {
        self.accounts.deinit();
        self.history.deinit();
    }

    pub fn addAccount(self: *Self, name: []const u8, account_type: account.AccountType, initial_balance: u64) !void {
        const _account = account.Account.init(self.next_account_id, name, account_type, initial_balance);
        try self.accounts.put(_account.id, _account);
        self.next_account_id += 1;
    }
};
