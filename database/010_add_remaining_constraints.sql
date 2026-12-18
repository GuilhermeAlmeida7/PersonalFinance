-- Added after transactions to resolve the invoices/transactions circular dependency.
ALTER TABLE invoices
    ADD CONSTRAINT fk_invoices_payment_transaction
    FOREIGN KEY (payment_transaction_id)
    REFERENCES transactions (id)
    ON DELETE RESTRICT;
