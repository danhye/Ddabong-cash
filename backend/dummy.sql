-- 1. 유저 1 (Customer)
INSERT INTO users (user_id, email, name, password_hash, user_status) 
VALUES (1, 'customer@test.com', '테스트고객', 'hash123', 'ACTIVE') 
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO customer (customer_id, nickname, phone1, phone2, phone3, default_address)
VALUES (1, '고객닉네임', '010', '1234', '5678', '서울시 강남구') 
ON CONFLICT (customer_id) DO NOTHING;

-- 2. 유저 2 (Business Owner)
INSERT INTO users (user_id, email, name, password_hash, user_status) 
VALUES (2, 'owner@test.com', '맛있는덮밥집사장님', 'hash123', 'ACTIVE') 
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO business (business_id, business_number, owner_name)
VALUES (2, '123-45-67890', '맛있는덮밥집사장님') 
ON CONFLICT (business_id) DO NOTHING;

-- 3. 가게 1 (Store)
INSERT INTO stores (store_id, store_name, store_tel1, store_tel2, store_tel3, store_default_address, store_status, store_operate, store_reward_amount, store_analysis_mode, business_id)
VALUES (1, '맛있는 덮밥집', '02', '123', '4567', '서울시 서초구 방배동', 'OPEN', 'ACTIVE', 100, 'LIGHT', 2) 
ON CONFLICT (store_id) DO NOTHING;

-- 4. 메뉴 1 (Menu)
INSERT INTO menus (menu_id, menu_name, price, menu_status, store_id)
VALUES (1, '연어덮밥', 12000, 'SALE', 1) 
ON CONFLICT (menu_id) DO NOTHING;

-- 시퀀스 동기화 (Auto Increment 오류 방지용)
SELECT setval('users_user_id_seq', (SELECT MAX(user_id) FROM users));
SELECT setval('stores_store_id_seq', (SELECT MAX(store_id) FROM stores));
SELECT setval('menus_menu_id_seq', (SELECT MAX(menu_id) FROM menus));
