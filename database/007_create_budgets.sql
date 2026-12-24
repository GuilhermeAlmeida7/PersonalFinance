CREATE TABLE budgets (
    id UUID CONSTRAINT pk_budgets PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID CONSTRAINT nn_budgets_user_id NOT NULL,
    category_id UUID CONSTRAINT nn_budgets_category_id NOT NULL,
    amount NUMERIC(18, 2) CONSTRAINT nn_budgets_amount NOT NULL,
    reference_month SMALLINT CONSTRAINT nn_budgets_reference_month NOT NULL,
    reference_year SMALLINT CONSTRAINT nn_budgets_reference_year NOT NULL,
    CONSTRAINT fk_budgets_user FOREIGN KEY (user_id)
        REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT fk_budgets_category_user FOREIGN KEY (category_id, user_id)
        REFERENCES categories (id, user_id) ON DELETE RESTRICT,
    CONSTRAINT ck_budgets_amount_positive CHECK (amount > 0),
    CONSTRAINT ck_budgets_reference_month CHECK (reference_month BETWEEN 1 AND 12),
    CONSTRAINT ck_budgets_reference_year_positive CHECK (reference_year > 0),
    CONSTRAINT uq_budgets_user_category_period
        UNIQUE (user_id, category_id, reference_month, reference_year)
);

CREATE INDEX ix_budgets_category_id ON budgets (category_id);
