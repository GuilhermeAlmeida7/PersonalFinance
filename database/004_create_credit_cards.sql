CREATE TABLE credit_cards (
    id UUID CONSTRAINT pk_credit_cards PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID CONSTRAINT nn_credit_cards_user_id NOT NULL,
    account_id UUID,
    name VARCHAR(100) CONSTRAINT nn_credit_cards_name NOT NULL,
    credit_limit NUMERIC(18, 2) CONSTRAINT nn_credit_cards_credit_limit NOT NULL,
    closing_day SMALLINT CONSTRAINT nn_credit_cards_closing_day NOT NULL,
    due_day SMALLINT CONSTRAINT nn_credit_cards_due_day NOT NULL,
    CONSTRAINT fk_credit_cards_user FOREIGN KEY (user_id)
        REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT fk_credit_cards_account_user FOREIGN KEY (account_id, user_id)
        REFERENCES accounts (id, user_id) ON DELETE RESTRICT,
    CONSTRAINT ck_credit_cards_credit_limit_positive CHECK (credit_limit > 0),
    CONSTRAINT ck_credit_cards_closing_day CHECK (closing_day BETWEEN 1 AND 31),
    CONSTRAINT ck_credit_cards_due_day CHECK (due_day BETWEEN 1 AND 31),
    CONSTRAINT uq_credit_cards_id_user_id UNIQUE (id, user_id)
);

CREATE INDEX ix_credit_cards_user_id ON credit_cards (user_id);
CREATE INDEX ix_credit_cards_account_id ON credit_cards (account_id)
    WHERE account_id IS NOT NULL;
