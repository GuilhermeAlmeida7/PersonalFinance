CREATE TABLE users (
    id UUID CONSTRAINT pk_users PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(150) CONSTRAINT nn_users_name NOT NULL,
    email VARCHAR(254) CONSTRAINT nn_users_email NOT NULL,
    password_hash TEXT CONSTRAINT nn_users_password_hash NOT NULL
);

CREATE UNIQUE INDEX ux_users_email_lower ON users (LOWER(email));
