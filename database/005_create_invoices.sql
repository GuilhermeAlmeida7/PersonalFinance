CREATE TABLE invoices (
    id UUID CONSTRAINT pk_invoices PRIMARY KEY DEFAULT gen_random_uuid(),
    credit_card_id UUID CONSTRAINT nn_invoices_credit_card_id NOT NULL,
    period_start DATE CONSTRAINT nn_invoices_period_start NOT NULL,
    period_end DATE CONSTRAINT nn_invoices_period_end NOT NULL,
    closing_date DATE CONSTRAINT nn_invoices_closing_date NOT NULL,
    due_date DATE CONSTRAINT nn_invoices_due_date NOT NULL,
    status VARCHAR(20) CONSTRAINT nn_invoices_status NOT NULL,
    payment_transaction_id UUID,
    CONSTRAINT fk_invoices_credit_card FOREIGN KEY (credit_card_id)
        REFERENCES credit_cards (id) ON DELETE RESTRICT,
    CONSTRAINT ck_invoices_status CHECK (status IN ('open', 'closed', 'paid')),
    CONSTRAINT ck_invoices_period_dates CHECK (period_start <= period_end),
    CONSTRAINT ck_invoices_closing_date CHECK (period_end <= closing_date),
    CONSTRAINT ck_invoices_due_date CHECK (closing_date <= due_date),
    CONSTRAINT ck_invoices_payment_status CHECK (
        (status = 'paid' AND payment_transaction_id IS NOT NULL)
        OR (status <> 'paid' AND payment_transaction_id IS NULL)
    ),
    CONSTRAINT uq_invoices_card_period UNIQUE (credit_card_id, period_start, period_end),
    CONSTRAINT uq_invoices_id_credit_card_id UNIQUE (id, credit_card_id),
    CONSTRAINT uq_invoices_payment_transaction_id UNIQUE (payment_transaction_id)
);

CREATE INDEX ix_invoices_credit_card_closing_date
    ON invoices (credit_card_id, closing_date);
