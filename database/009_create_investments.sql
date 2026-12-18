CREATE TABLE investments (
    id UUID CONSTRAINT pk_investments PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID CONSTRAINT nn_investments_user_id NOT NULL,
    account_id UUID,
    name VARCHAR(150) CONSTRAINT nn_investments_name NOT NULL,
    type VARCHAR(50) CONSTRAINT nn_investments_type NOT NULL,
    invested_amount NUMERIC(18, 2) CONSTRAINT nn_investments_invested_amount NOT NULL,
    current_amount NUMERIC(18, 2) CONSTRAINT nn_investments_current_amount NOT NULL,
    investment_date DATE CONSTRAINT nn_investments_investment_date NOT NULL,
    CONSTRAINT fk_investments_user FOREIGN KEY (user_id)
        REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT fk_investments_account_user FOREIGN KEY (account_id, user_id)
        REFERENCES accounts (id, user_id) ON DELETE RESTRICT,
    CONSTRAINT ck_investments_invested_amount_nonnegative CHECK (invested_amount >= 0),
    CONSTRAINT ck_investments_current_amount_nonnegative CHECK (current_amount >= 0)
);

CREATE INDEX ix_investments_user_id ON investments (user_id);
CREATE INDEX ix_investments_account_id ON investments (account_id)
    WHERE account_id IS NOT NULL;
