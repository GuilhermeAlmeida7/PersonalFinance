CREATE TABLE accounts (
    id UUID CONSTRAINT pk_accounts PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID CONSTRAINT nn_accounts_user_id NOT NULL,
    name VARCHAR(100) CONSTRAINT nn_accounts_name NOT NULL,
    type VARCHAR(30) CONSTRAINT nn_accounts_type NOT NULL,
    initial_balance NUMERIC(18, 2) CONSTRAINT nn_accounts_initial_balance NOT NULL DEFAULT 0,
    CONSTRAINT fk_accounts_user FOREIGN KEY (user_id)
        REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT ck_accounts_type CHECK (
        type IN ('checking', 'savings', 'digital_wallet', 'cash')
    ),
    CONSTRAINT uq_accounts_id_user_id UNIQUE (id, user_id)
);

CREATE INDEX ix_accounts_user_id ON accounts (user_id);
