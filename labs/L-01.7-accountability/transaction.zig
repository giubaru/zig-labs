const std = @import("std");

pub const TransactionType = enum { Transfer, Payment, Adjustment, Deposit };

pub const Transaction = struct {
    id: u64,
    account_id: u64,
    amount: i64,
    transaction_type: TransactionType,
    description: []const u8,
    timestamp: i64,
};
