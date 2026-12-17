-- Роли и наследование прав
CREATE ROLE loyalty_owner NOLOGIN;
CREATE ROLE loyalty_manager NOLOGIN;
CREATE ROLE loyalty_operator NOLOGIN;
GRANT loyalty_operator TO loyalty_manager;
GRANT USAGE ON SCHEMA public TO loyalty_operator;
GRANT SELECT ON guests, loyalty_cards, bonus_transactions TO loyalty_operator;
GRANT INSERT ON bonus_transactions TO loyalty_operator;
GRANT SELECT, INSERT, UPDATE ON guests, loyalty_cards TO loyalty_manager;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO loyalty_manager;
-- Запрет изменения уровня карты оператором (колоночные права)
REVOKE UPDATE (card_level, balance, total_earned) ON loyalty_cards FROM loyalty_operator;
-- Проверка ролей и выданных прав
SELECT r.rolname, r.rolcanlogin FROM pg_roles r WHERE r.rolname LIKE 'loyalty_%' ORDER BY 1;
SELECT grantee, table_name, privilege_type, column_name FROM information_schema.role_column_grants WHERE grantee LIKE 'loyalty_%' ORDER BY 1,2,3;
