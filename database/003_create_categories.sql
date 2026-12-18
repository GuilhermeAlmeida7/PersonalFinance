CREATE TABLE categories (
    id UUID CONSTRAINT pk_categories PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID CONSTRAINT nn_categories_user_id NOT NULL,
    name VARCHAR(100) CONSTRAINT nn_categories_name NOT NULL,
    type VARCHAR(20) CONSTRAINT nn_categories_type NOT NULL,
    CONSTRAINT fk_categories_user FOREIGN KEY (user_id)
        REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT ck_categories_type CHECK (type IN ('income', 'expense')),
    CONSTRAINT uq_categories_id_user_id UNIQUE (id, user_id)
);

CREATE UNIQUE INDEX ux_categories_user_name_type_lower
    ON categories (user_id, LOWER(name), type);
