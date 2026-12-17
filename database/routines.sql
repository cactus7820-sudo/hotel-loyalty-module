-- Начисление бонусов: идемпотентность обеспечивается уникальным индексом
CREATE OR REPLACE FUNCTION add_booking_points(p_card_id BIGINT,p_booking_id BIGINT,p_points INTEGER)
RETURNS VOID LANGUAGE plpgsql AS $$
BEGIN
 IF p_points <= 0 THEN RAISE EXCEPTION 'Points must be positive'; END IF;
 UPDATE loyalty_cards SET balance=balance+p_points,total_earned=total_earned+p_points
 WHERE card_id=p_card_id AND is_active;
 IF NOT FOUND THEN RAISE EXCEPTION 'Active card not found'; END IF;
 INSERT INTO bonus_transactions(card_id,booking_id,tx_type,points,description)
 VALUES(p_card_id,p_booking_id,'EARN',p_points,'Начисление за бронирование');
EXCEPTION WHEN unique_violation THEN
 RAISE NOTICE 'Transaction already exists for this booking';
END; $$;
-- Списание с проверкой достаточности баланса в одной транзакции
CREATE OR REPLACE FUNCTION spend_booking_points(p_card_id BIGINT,p_booking_id BIGINT,p_points INTEGER)
RETURNS VOID LANGUAGE plpgsql AS $$
BEGIN
 IF p_points <= 0 THEN RAISE EXCEPTION 'Points must be positive'; END IF;
 UPDATE loyalty_cards SET balance=balance-p_points
 WHERE card_id=p_card_id AND is_active AND balance>=p_points;
 IF NOT FOUND THEN RAISE EXCEPTION 'Insufficient balance or inactive card'; END IF;
 INSERT INTO bonus_transactions(card_id,booking_id,tx_type,points,description)
 VALUES(p_card_id,p_booking_id,'SPEND',p_points,'Списание за бронирование');
END; $$;
