-- =============================================
-- V6__add_dummy_accounts.sql
-- SSAFY 금융 API 더미 계좌 테이블 생성 및 데이터 삽입
-- =============================================

CREATE TABLE dummy_accounts (
                                account_no  VARCHAR(16)     NOT NULL,
                                user_key    VARCHAR(40)     NOT NULL,
                                user_id     VARCHAR(50)     NOT NULL,
                                CONSTRAINT PK_DUMMY_ACCOUNTS PRIMARY KEY (account_no)
);

COMMENT ON COLUMN dummy_accounts.account_no IS 'SSAFY 금융 API 계좌번호';
COMMENT ON COLUMN dummy_accounts.user_key   IS 'SSAFY 금융 API userKey';
COMMENT ON COLUMN dummy_accounts.user_id    IS 'SSAFY 금융 API userId';

-- 더미 계좌 데이터 삽입 (user7 제외)
INSERT INTO dummy_accounts (account_no, user_key, user_id) VALUES
                                                               ('9997315284173850', '31e3c216-d411-442a-8282-2a85112a7203', 'user1@test.com'),
                                                               ('9994323215855649', '0a638b34-f3fb-48b1-93f5-1437ef2b70c8', 'user2@test.com'),
                                                               ('9996775235441185', 'bf640b83-a862-40e9-91e7-aab2ae8d243e', 'user3@test.com'),
                                                               ('9995133500373243', 'a51feff5-cbdf-4a00-a3e8-beab3a53b37a', 'user4@test.com'),
                                                               ('9998248721134636', '82f4b436-2214-4afa-8349-2588c07163ee', 'user5@test.com'),
                                                               ('9996076119752726', '52e5be48-002f-410f-9821-30f84a80e1d9', 'user6@test.com'),
                                                               ('9992366393398829', '5edd1acc-7685-470f-8ea3-742f272b060c', 'user8@test.com'),
                                                               ('9991237179958698', 'a23c2088-e885-4054-bb0f-556ac0213701', 'user9@test.com'),
                                                               ('9997872504961989', '6a2554ce-8310-4677-b794-1bab8a06c64f', 'user10@test.com'),
                                                               ('9992566983398989', '139c2d5d-ff2a-4fa2-a01b-e112b3382c48', 'jimin5305@ssafy.com'),
                                                               ('9993543797018335', '983bb1d5-4451-4c8e-a292-dec369102274', 'tnwl5162@ssafy.com'),
                                                               ('9998902464412287', '2c21eb36-2609-4ddd-8e40-0c5e0416dec8', 'hyunmeesun@ssafy.com'),
                                                               ('9996065649925587', 'ccd99c8d-b27d-41e0-9519-aa52b380f7d5', 'jinhyeok9290@ssafy.com'),
                                                               ('9996429896838263', '32619718-5c0d-425c-a134-7b1890517e06', 'dan0628@ssafy.com'),
                                                               ('9997105607464993', '31e799ac-4d18-451d-ab4e-3155836e387a', 'kabyho3513@ssafy.com');-- =============================================
-- V6__add_dummy_accounts.sql
-- SSAFY 금융 API 더미 계좌 테이블 생성 및 데이터 삽입
-- =============================================

CREATE TABLE dummy_accounts (
                                account_no  VARCHAR(16)     NOT NULL,
                                user_key    VARCHAR(40)     NOT NULL,
                                user_id     VARCHAR(50)     NOT NULL,
                                CONSTRAINT PK_DUMMY_ACCOUNTS PRIMARY KEY (account_no)
);

COMMENT ON COLUMN dummy_accounts.account_no IS 'SSAFY 금융 API 계좌번호';
COMMENT ON COLUMN dummy_accounts.user_key   IS 'SSAFY 금융 API userKey';
COMMENT ON COLUMN dummy_accounts.user_id    IS 'SSAFY 금융 API userId';

-- 더미 계좌 데이터 삽입 (user7 제외)
INSERT INTO dummy_accounts (account_no, user_key, user_id) VALUES
                                                               ('9997315284173850', '31e3c216-d411-442a-8282-2a85112a7203', 'user1@test.com'),
                                                               ('9994323215855649', '0a638b34-f3fb-48b1-93f5-1437ef2b70c8', 'user2@test.com'),
                                                               ('9996775235441185', 'bf640b83-a862-40e9-91e7-aab2ae8d243e', 'user3@test.com'),
                                                               ('9995133500373243', 'a51feff5-cbdf-4a00-a3e8-beab3a53b37a', 'user4@test.com'),
                                                               ('9998248721134636', '82f4b436-2214-4afa-8349-2588c07163ee', 'user5@test.com'),
                                                               ('9996076119752726', '52e5be48-002f-410f-9821-30f84a80e1d9', 'user6@test.com'),
                                                               ('9992366393398829', '5edd1acc-7685-470f-8ea3-742f272b060c', 'user8@test.com'),
                                                               ('9991237179958698', 'a23c2088-e885-4054-bb0f-556ac0213701', 'user9@test.com'),
                                                               ('9997872504961989', '6a2554ce-8310-4677-b794-1bab8a06c64f', 'user10@test.com'),
                                                               ('9992566983398989', '139c2d5d-ff2a-4fa2-a01b-e112b3382c48', 'jimin5305@ssafy.com'),
                                                               ('9993543797018335', '983bb1d5-4451-4c8e-a292-dec369102274', 'tnwl5162@ssafy.com'),
                                                               ('9998902464412287', '2c21eb36-2609-4ddd-8e40-0c5e0416dec8', 'hyunmeesun@ssafy.com'),
                                                               ('9996065649925587', 'ccd99c8d-b27d-41e0-9519-aa52b380f7d5', 'jinhyeok9290@ssafy.com'),
                                                               ('9996429896838263', '32619718-5c0d-425c-a134-7b1890517e06', 'dan0628@ssafy.com'),
                                                               ('9997105607464993', '31e799ac-4d18-451d-ab4e-3155836e387a', 'kabyho3513@ssafy.com'),
                                                               ('9990398887381489', 'f2c0bb9b-9c3c-44a9-9d56-1a650f08fcbb', 'ddabong@ssafy.com'),
                                                               ('9992433067036285', '88f69989-740d-4b62-8f9a-3e19d0484440', 'business@test.com');
