CREATE TABLE financial_goals (
    id UUID CONSTRAINT pk_financial_goals PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID CONSTRAINT nn_financial_goals_user_id NOT NULL,
    name VARCHAR(150) CONSTRAINT nn_financial_goals_name NOT NULL,
    description VARCHAR(500),
    target_amount NUMERIC(18, 2) CONSTRAINT nn_financial_goals_target_amount NOT NULL,
    current_amount NUMERIC(18, 2) CONSTRAINT nn_financial_goals_current_amount NOT NULL DEFAULT 0,
    target_date DATE,
    CONSTRAINT fk_financial_goals_user FOREIGN KEY (user_id)
        REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT ck_financial_goals_target_amount_positive CHECK (target_amount > 0),
    CONSTRAINT ck_financial_goals_current_amount_nonnegative CHECK (current_amount >= 0)
);

CREATE INDEX ix_financial_goals_user_id ON financial_goals (user_id);
