-- =====================================================================
-- 테스트용 샘플 데이터
-- 로그인 이메일/비밀번호
--   점주: biz_test@test.com  / 12345678
--   고객: customer_test@test.com / 12345678
--   고객2: ssafy@ssafy.com / 12345678 (강병호)
-- =====================================================================

DO $$
DECLARE
    v_biz_user_id   INTEGER;
    v_cust_user_id  INTEGER;
    v_store_id      INTEGER;
    v_menu1_id      INTEGER;
    v_menu2_id      INTEGER;
    v_menu3_id      INTEGER;
    v_order1_id     INTEGER;
    v_order2_id     INTEGER;
    v_order3_id     INTEGER;
    v_order4_id     INTEGER;
BEGIN

    -- ==================== 점주 계정 ====================
    INSERT INTO users (email, name, password_hash, user_status, created_at, updated_at)
    VALUES (
        'biz_test@test.com',
        '테스트점주',
        '$2a$10$oVDH/4sZK7N5.pDkIlDuPunKkGMvQ.1OFJjSwTHGqNMrF0hGsePiG',
        'ACTIVE',
        NOW(), NOW()
    )
    ON CONFLICT (email) DO UPDATE SET user_status = 'ACTIVE'
    RETURNING user_id INTO v_biz_user_id;

    INSERT INTO business (business_id, business_number, owner_name, created_at, updated_at)
    VALUES (v_biz_user_id, '000-00-00001', '홍길동', NOW(), NOW())
    ON CONFLICT (business_id) DO NOTHING;

    -- ==================== 고객 계정 ====================
    INSERT INTO users (email, name, password_hash, user_status, created_at, updated_at)
    VALUES (
        'customer_test@test.com',
        '테스트고객',
        '$2a$10$oVDH/4sZK7N5.pDkIlDuPunKkGMvQ.1OFJjSwTHGqNMrF0hGsePiG',
        'ACTIVE',
        NOW(), NOW()
    )
    ON CONFLICT (email) DO UPDATE SET user_status = 'ACTIVE'
    RETURNING user_id INTO v_cust_user_id;

    INSERT INTO customer (customer_id, nickname, phone1, phone2, phone3,
                          default_address, detail_address, created_at, updated_at)
    VALUES (v_cust_user_id, '치킨러버', '010', '1234', '5678',
            '서울시 강남구 테헤란로 123', '101호', NOW(), NOW())
    ON CONFLICT (customer_id) DO NOTHING;

    -- ==================== 가게 ====================
    INSERT INTO stores (store_name, store_tel1, store_tel2, store_tel3,
                        store_default_address, store_detail_address,
                        store_status, store_operate, store_reward_amount,
                        store_analysis_mode, business_id, created_at, updated_at)
    VALUES ('맛있는 치킨', '02', '1234', '5678',
            '서울시 강남구 테헤란로 100', '1층',
            'OPEN', 'ACTIVE', 200,
            'LIGHT', v_biz_user_id, NOW(), NOW())
    RETURNING store_id INTO v_store_id;

    -- ==================== 메뉴 ====================
    INSERT INTO menus (store_id, menu_name, price, menu_status, created_at, updated_at)
    VALUES (v_store_id, '후라이드치킨', 18000, 'SALE', NOW(), NOW())
    RETURNING menu_id INTO v_menu1_id;

    INSERT INTO menus (store_id, menu_name, price, menu_status, created_at, updated_at)
    VALUES (v_store_id, '양념치킨', 19000, 'SALE', NOW(), NOW())
    RETURNING menu_id INTO v_menu2_id;

    INSERT INTO menus (store_id, menu_name, price, menu_status, created_at, updated_at)
    VALUES (v_store_id, '콜라', 2000, 'SALE', NOW(), NOW())
    RETURNING menu_id INTO v_menu3_id;

    -- ==================== 주문 1: CREATED (신규 주문) ====================
    INSERT INTO orders (store_id, customer_id, order_amount, order_status,
                        review_contract_agreed, reward_pool, like_quota,
                        created_at, updated_at)
    VALUES (v_store_id, v_cust_user_id, 22000, 'CREATED',
            false, 400, 2,
            NOW() - INTERVAL '30 minutes', NOW() - INTERVAL '30 minutes')
    RETURNING order_id INTO v_order1_id;

    INSERT INTO order_items (order_id, menu_id, quantity, created_at, updated_at)
    VALUES (v_order1_id, v_menu1_id, 1, NOW(), NOW()),
           (v_order1_id, v_menu3_id, 2, NOW(), NOW());

    -- ==================== 주문 2: CREATED (리뷰 동의 포함) ====================
    INSERT INTO orders (store_id, customer_id, order_amount, order_status,
                        review_contract_agreed, reward_pool, like_quota,
                        created_at, updated_at)
    VALUES (v_store_id, v_cust_user_id, 19000, 'CREATED',
            true, 380, 2,
            NOW() - INTERVAL '10 minutes', NOW() - INTERVAL '10 minutes')
    RETURNING order_id INTO v_order2_id;

    INSERT INTO order_items (order_id, menu_id, quantity, created_at, updated_at)
    VALUES (v_order2_id, v_menu2_id, 1, NOW(), NOW());

    -- ==================== 주문 3: DELIVERED (배달 완료 + 정산) ====================
    INSERT INTO orders (store_id, customer_id, order_amount, order_status,
                        review_contract_agreed, delivered_at, reward_pool, like_quota,
                        created_at, updated_at)
    VALUES (v_store_id, v_cust_user_id, 20000, 'DELIVERED',
            true, NOW() - INTERVAL '2 days', 400, 2,
            NOW() - INTERVAL '3 days', NOW() - INTERVAL '2 days')
    RETURNING order_id INTO v_order3_id;

    INSERT INTO order_items (order_id, menu_id, quantity, created_at, updated_at)
    VALUES (v_order3_id, v_menu1_id, 1, NOW(), NOW()),
           (v_order3_id, v_menu3_id, 1, NOW(), NOW());

    INSERT INTO settlements (order_id, total_reward_pool, reward_paid, reward_refunded, settled_at)
    VALUES (v_order3_id, 400, 320, 80, NOW() - INTERVAL '2 days');

    -- ==================== 주문 4: CANCELLED (취소) ====================
    INSERT INTO orders (store_id, customer_id, order_amount, order_status,
                        review_contract_agreed, reward_pool, like_quota,
                        created_at, updated_at)
    VALUES (v_store_id, v_cust_user_id, 18000, 'CANCELLED',
            false, 400, 2,
            NOW() - INTERVAL '5 days', NOW() - INTERVAL '5 days')
    RETURNING order_id INTO v_order4_id;

    INSERT INTO order_items (order_id, menu_id, quantity, created_at, updated_at)
    VALUES (v_order4_id, v_menu1_id, 1, NOW(), NOW());

    RAISE NOTICE '=== 테스트 데이터 생성 완료 ===';
    RAISE NOTICE '점주 user_id(= business_id): %', v_biz_user_id;
    RAISE NOTICE '고객 user_id(= customer_id): %', v_cust_user_id;
    RAISE NOTICE '가게 store_id: %', v_store_id;
    RAISE NOTICE '주문 IDs - CREATED: %, %, DELIVERED: %, CANCELLED: %',
                 v_order1_id, v_order2_id, v_order3_id, v_order4_id;

END $$;
