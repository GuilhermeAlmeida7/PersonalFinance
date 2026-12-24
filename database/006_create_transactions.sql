CREATE TABLE transactions (
    id UUID CONSTRAINT pk_transactions PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID CONSTRAINT nn_transactions_user_id NOT NULL,
    account_id UUID,
    category_id UUID CONSTRAINT nn_transactions_category_id NOT NULL,
    credit_card_id UUID,
    invoice_id UUID,
    description VARCHAR(255) CONSTRAINT nn_transactions_description NOT NULL,
    amount NUMERIC(18, 2) CONSTRAINT nn_transactions_amount NOT NULL,
    type VARCHAR(20) CONSTRAINT nn_transactions_type NOT NULL,
    transaction_date DATE CONSTRAINT nn_transactions_transaction_date NOT NULL,
    CONSTRAINT fk_transactions_user FOREIGN KEY (user_id)
        REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT fk_transactions_account_user FOREIGN KEY (account_id, user_id)
        REFERENCES accounts (id, user_id) ON DELETE RESTRICT,
    CONSTRAINT fk_transactions_category_user FOREIGN KEY (category_id, user_id)
        REFERENCES categories (id, user_id) ON DELETE RESTRICT,
    CONSTRAINT fk_transactions_credit_card_user FOREIGN KEY (credit_card_id, user_id)
        REFERENCES credit_cards (id, user_id) ON DELETE RESTRICT,
    CONSTRAINT fk_transactions_invoice_card FOREIGN KEY (invoice_id, credit_card_id)
        REFERENCES invoices (id, credit_card_id) ON DELETE RESTRICT,
    CONSTRAINT ck_transactions_amount_positive CHECK (amount > 0),
    CONSTRAINT ck_transactions_type CHECK (type IN ('income', 'expense')),
    CONSTRAINT ck_transactions_source CHECK (
        (account_id IS NOT NULL AND credit_card_id IS NULL AND invoice_id IS NULL)
        OR (account_id IS NULL AND credit_card_id IS NOT NULL)
    )
);

CREATE INDEX ix_transactions_user_date ON transactions (user_id, transaction_date);
CREATE INDEX ix_transactions_account_date ON transactions (account_id, transaction_date)
    WHERE account_id IS NOT NULL;
CREATE INDEX ix_transactions_category_date ON transactions (category_id, transaction_date);
CREATE INDEX ix_transactions_credit_card_date ON transactions (credit_card_id, transaction_date)
    WHERE credit_card_id IS NOT NULL;
CREATE INDEX ix_transactions_invoice_id ON transactions (invoice_id)
    WHERE invoice_id IS NOT NULL;
