CREATE DATABASE hotel_loyalty;
\c hotel_loyalty

CREATE TABLE guests (
 guest_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 last_name VARCHAR(80) NOT NULL,
 first_name VARCHAR(80) NOT NULL,
 email VARCHAR(254) NOT NULL UNIQUE,
 phone VARCHAR(20) UNIQUE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE loyalty_cards (
 card_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 guest_id BIGINT NOT NULL UNIQUE REFERENCES guests(guest_id),
 card_number VARCHAR(16) NOT NULL UNIQUE,
 card_level VARCHAR(12) NOT NULL DEFAULT 'Silver' CHECK(card_level IN ('Silver','Gold','Platinum')),
 balance INTEGER NOT NULL DEFAULT 0 CHECK(balance >= 0),
 total_earned BIGINT NOT NULL DEFAULT 0 CHECK(total_earned >= 0),
 is_active BOOLEAN NOT NULL DEFAULT TRUE,
 issued_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE bonus_transactions (
 tx_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 card_id BIGINT NOT NULL REFERENCES loyalty_cards(card_id),
 booking_id BIGINT,
 tx_type VARCHAR(8) NOT NULL CHECK(tx_type IN ('EARN','SPEND')),
 points INTEGER NOT NULL CHECK(points > 0),
 description TEXT,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX uq_tx_booking ON bonus_transactions(card_id,booking_id,tx_type) WHERE booking_id IS NOT NULL;
CREATE INDEX idx_tx_card_created ON bonus_transactions(card_id,created_at DESC);
CREATE INDEX idx_guests_last_name ON guests(last_name);
