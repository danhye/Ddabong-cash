-- =============================================
-- V1__init_schema.sql
-- 전체 테이블 생성 및 제약조건 설정
-- =============================================

-- users
CREATE TABLE users (
                       user_id         SERIAL          NOT NULL,
                       email           VARCHAR(255)    NOT NULL,
                       name            VARCHAR(50)     NOT NULL,
                       password_hash   VARCHAR(60)     NOT NULL,
                       user_status     VARCHAR(20)     NOT NULL    DEFAULT 'ACTIVE',
                       last_login_at   TIMESTAMP,
                       created_at      TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                       updated_at      TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                       CONSTRAINT PK_USERS PRIMARY KEY (user_id),
                       CONSTRAINT UQ_USERS_EMAIL UNIQUE (email)
);

COMMENT ON COLUMN users.email           IS '로그인아이디';
COMMENT ON COLUMN users.name            IS '성명';
COMMENT ON COLUMN users.password_hash   IS '암호화된 비밀번호 (BCrypt 60자)';
COMMENT ON COLUMN users.user_status     IS '계정 상태값 (ACTIVE, INACTIVE)';
COMMENT ON COLUMN users.last_login_at   IS '마지막 로그인 시간';
COMMENT ON COLUMN users.created_at      IS '생성시각';
COMMENT ON COLUMN users.updated_at      IS '수정시각';

-- customer
CREATE TABLE customer (
                          customer_id     INTEGER         NOT NULL,
                          nickname        VARCHAR(50)     NOT NULL,
                          phone1          VARCHAR(3)      NOT NULL,
                          phone2          VARCHAR(4)      NOT NULL,
                          phone3          VARCHAR(4)      NOT NULL,
                          default_address VARCHAR(255)    NOT NULL,
                          detail_address  VARCHAR(255),
                          created_at      TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                          updated_at      TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                          CONSTRAINT PK_CUSTOMER PRIMARY KEY (customer_id),
                          CONSTRAINT FK_USERS_TO_CUSTOMER
                              FOREIGN KEY (customer_id) REFERENCES users (user_id)  -- ✅ 수정
);

COMMENT ON COLUMN customer.nickname         IS '사용자 닉네임';
COMMENT ON COLUMN customer.phone1           IS '사용자 연락처1';
COMMENT ON COLUMN customer.phone2           IS '사용자 연락처2';
COMMENT ON COLUMN customer.phone3           IS '사용자 연락처3';
COMMENT ON COLUMN customer.default_address  IS '기본주소';
COMMENT ON COLUMN customer.detail_address   IS '상세주소';
COMMENT ON COLUMN customer.created_at       IS '생성시각';
COMMENT ON COLUMN customer.updated_at       IS '수정시각';

-- business
CREATE TABLE business (
                          business_id     INTEGER         NOT NULL,
                          business_number VARCHAR(12)     NOT NULL,
                          owner_name      VARCHAR(100)    NOT NULL,
                          account_no      VARCHAR(20),
                          bank_code       VARCHAR(3),
                          created_at      TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                          updated_at      TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                          CONSTRAINT PK_BUSINESS PRIMARY KEY (business_id),
                          CONSTRAINT UQ_BUSINESS_NUMBER UNIQUE (business_number),
                          CONSTRAINT FK_USERS_TO_BUSINESS
                              FOREIGN KEY (business_id) REFERENCES users (user_id)
);

COMMENT ON COLUMN business.business_number  IS '사업자등록번호';
COMMENT ON COLUMN business.owner_name       IS '사업자명';
COMMENT ON COLUMN business.account_no       IS '계좌번호';
COMMENT ON COLUMN business.bank_code        IS '은행코드';
COMMENT ON COLUMN business.created_at       IS '생성시각';
COMMENT ON COLUMN business.updated_at       IS '수정시각';

-- accounts
CREATE TABLE accounts (
                          account_id          SERIAL          NOT NULL,
                          bank_code           VARCHAR(3)      NOT NULL,
                          account_number      VARCHAR(255)    NOT NULL,
                          account_holder_name VARCHAR(255)    NOT NULL,
                          created_at          TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                          updated_at          TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                          user_id             INTEGER         NOT NULL,
                          CONSTRAINT PK_ACCOUNTS PRIMARY KEY (account_id),
                          CONSTRAINT FK_USERS_TO_ACCOUNTS
                              FOREIGN KEY (user_id) REFERENCES users (user_id)  -- ✅ 수정
);

COMMENT ON COLUMN accounts.bank_code            IS '은행식별코드';
COMMENT ON COLUMN accounts.account_number       IS '암호화된 계좌번호 (AES-256)';
COMMENT ON COLUMN accounts.account_holder_name  IS '암호화된 예금주명 (AES-256)';
COMMENT ON COLUMN accounts.created_at           IS '등록시각';
COMMENT ON COLUMN accounts.updated_at           IS '수정시각';
COMMENT ON COLUMN accounts.user_id              IS '계좌 소유자';

-- wallets
CREATE TABLE wallets (
                         wallet_id       SERIAL          NOT NULL,
                         wallet_type     VARCHAR(20)     NOT NULL    DEFAULT 'CUSTOMER',
                         wallet_address  VARCHAR(42)     NOT NULL,
                         balance         INTEGER         NOT NULL    DEFAULT 0,
                         created_at      TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                         updated_at      TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                         user_id         INTEGER,
                         CONSTRAINT PK_WALLETS PRIMARY KEY (wallet_id),
                         CONSTRAINT FK_USERS_TO_WALLETS
                             FOREIGN KEY (user_id) REFERENCES users (user_id)  -- ✅ 수정
);

COMMENT ON COLUMN wallets.wallet_type     IS '지갑유형 (CUSTOMER, PLATFORM)';
COMMENT ON COLUMN wallets.wallet_address  IS '사용자의 온체인 지갑주소';
COMMENT ON COLUMN wallets.balance         IS '현재 사용가능한 토큰잔액';
COMMENT ON COLUMN wallets.created_at      IS '생성시각';
COMMENT ON COLUMN wallets.updated_at      IS '수정시각';
COMMENT ON COLUMN wallets.user_id         IS '고객 지갑일시 연결되는 사용자';

-- wallet_transactions
CREATE TABLE wallet_transactions (
                                     wallet_transaction_id   SERIAL          NOT NULL,
                                     tx_type                 VARCHAR(30)     NOT NULL,
                                     tx_direction            VARCHAR(10)     NOT NULL,
                                     tx_amount               INTEGER         NOT NULL,
                                     reference_id            INTEGER         NOT NULL,
                                     created_at              TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                                     wallet_id               INTEGER         NOT NULL,
                                     CONSTRAINT PK_WALLET_TRANSACTIONS PRIMARY KEY (wallet_transaction_id),
                                     CONSTRAINT FK_WALLETS_TO_WALLET_TRANSACTIONS
                                         FOREIGN KEY (wallet_id) REFERENCES wallets (wallet_id)
);

COMMENT ON COLUMN wallet_transactions.tx_type       IS '지갑거래유형 (FUND, REWARD, EXCHANGE, REFUND)';
COMMENT ON COLUMN wallet_transactions.tx_direction  IS '입출금방향 (IN, OUT)';
COMMENT ON COLUMN wallet_transactions.tx_amount     IS '변동토큰수량';
COMMENT ON COLUMN wallet_transactions.reference_id  IS '연결된 서비스 엔티티의 기본키 값';
COMMENT ON COLUMN wallet_transactions.created_at    IS '지갑거래 생성시각';

-- stores
CREATE TABLE stores (
                        store_id                SERIAL          NOT NULL,
                        store_name              VARCHAR(100)    NOT NULL,
                        store_image             VARCHAR(500),
                        store_tel1              VARCHAR(3)      NOT NULL,
                        store_tel2              VARCHAR(4)      NOT NULL,
                        store_tel3              VARCHAR(4)      NOT NULL,
                        store_default_address   VARCHAR(255)    NOT NULL,
                        store_detail_address    VARCHAR(255),
                        store_status            VARCHAR(20)     NOT NULL    DEFAULT 'OPEN',
                        store_operate           VARCHAR(20)     NOT NULL    DEFAULT 'ACTIVE',
                        store_category          VARCHAR(20)     NOT NULL,
                        store_reward_amount     INTEGER         NOT NULL,
                        store_analysis_mode     VARCHAR(20)     NOT NULL,
                        created_at              TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                        updated_at              TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                        business_id             INTEGER         NOT NULL,
                        CONSTRAINT PK_STORES PRIMARY KEY (store_id),
                        CONSTRAINT FK_BUSINESS_TO_STORES
                            FOREIGN KEY (business_id) REFERENCES business (business_id),
                        CONSTRAINT CHK_STORE_CATEGORY
                            CHECK (store_category IN ('치킨', '피자', '한식', '카페', '디저트', '1인분'))
);

COMMENT ON COLUMN stores.store_name             IS '상호명';
COMMENT ON COLUMN stores.store_image            IS '가게대표이미지URL';
COMMENT ON COLUMN stores.store_tel1             IS '가게 연락처1';
COMMENT ON COLUMN stores.store_tel2             IS '가게 연락처2';
COMMENT ON COLUMN stores.store_tel3             IS '가게 연락처3';
COMMENT ON COLUMN stores.store_default_address  IS '가게 기본주소';
COMMENT ON COLUMN stores.store_detail_address   IS '가게 상세주소';
COMMENT ON COLUMN stores.store_status           IS '가게현재상태 (OPEN, CLOSED)';
COMMENT ON COLUMN stores.store_operate          IS '가게폐업여부 (ACTIVE, INACTIVE)';
COMMENT ON COLUMN stores.store_category         IS '가게 카테고리 (치킨, 피자, 한식, 카페, 디저트, 1인분)';
COMMENT ON COLUMN stores.store_reward_amount    IS '주문금액  1만원당 적용되는 보상토큰량';
COMMENT ON COLUMN stores.store_analysis_mode    IS '현재 기본 설정값 (LIGHT, CLUSTERING)';
COMMENT ON COLUMN stores.created_at             IS '생성시각';
COMMENT ON COLUMN stores.updated_at             IS '수정시각';

-- menus
CREATE TABLE menus (
                       menu_id     SERIAL          NOT NULL,
                       menu_name   VARCHAR(100)    NOT NULL,
                       menu_image  VARCHAR(500),
                       price       INTEGER         NOT NULL,
                       menu_status VARCHAR(20)     NOT NULL    DEFAULT 'SALE',
                       created_at  TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                       updated_at  TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                       store_id    INTEGER         NOT NULL,
                       CONSTRAINT PK_MENUS PRIMARY KEY (menu_id),
                       CONSTRAINT FK_STORES_TO_MENUS
                           FOREIGN KEY (store_id) REFERENCES stores (store_id)
);

COMMENT ON COLUMN menus.menu_name   IS '메뉴명';
COMMENT ON COLUMN menus.menu_image  IS '메뉴이미지URL';
COMMENT ON COLUMN menus.price       IS '메뉴가격(원 단위)';
COMMENT ON COLUMN menus.menu_status IS '판매상태 (SALE, SOLDOUT, STOP)';
COMMENT ON COLUMN menus.created_at  IS '생성시각';
COMMENT ON COLUMN menus.updated_at  IS '수정시각';

-- orders
CREATE TABLE orders (
                        order_id                SERIAL          NOT NULL,
                        order_amount            INTEGER         NOT NULL,
                        order_status            VARCHAR(20)     NOT NULL    DEFAULT 'CREATED',
                        review_contract_agreed  BOOLEAN         NOT NULL    DEFAULT false,
                        delivered_at            TIMESTAMP,
                        reward_pool             INTEGER         NOT NULL,
                        like_quota              SMALLINT        NOT NULL    DEFAULT 0,
                        created_at              TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                        updated_at              TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                        store_id                INTEGER         NOT NULL,
                        customer_id             INTEGER         NOT NULL,
                        CONSTRAINT PK_ORDERS PRIMARY KEY (order_id),
                        CONSTRAINT FK_STORES_TO_ORDERS
                            FOREIGN KEY (store_id) REFERENCES stores (store_id),
                        CONSTRAINT FK_CUSTOMER_TO_ORDERS
                            FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
);

COMMENT ON COLUMN orders.order_amount           IS '주문총액(원 단위)';
COMMENT ON COLUMN orders.order_status           IS '주문상태 (CREATED, CONFIRMED, DELIVERED, CANCELLED)';
COMMENT ON COLUMN orders.review_contract_agreed IS '리뷰이벤트 동의 여부';
COMMENT ON COLUMN orders.delivered_at           IS '배달완료시각';
COMMENT ON COLUMN orders.reward_pool            IS '주문시점에 확정된 보상금 (like_quota * store_reward_amount)';
COMMENT ON COLUMN orders.like_quota             IS '좋아요 권한수 floor(order_amount / 10000)';
COMMENT ON COLUMN orders.created_at             IS '생성시각';
COMMENT ON COLUMN orders.updated_at             IS '수정시각';

-- order_items
CREATE TABLE order_items (
                             order_item_id   SERIAL      NOT NULL,
                             quantity        SMALLINT    NOT NULL,
                             created_at      TIMESTAMP   NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                             updated_at      TIMESTAMP   NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                             order_id        INTEGER     NOT NULL,
                             menu_id         INTEGER     NOT NULL,
                             CONSTRAINT PK_ORDER_ITEMS PRIMARY KEY (order_item_id),
                             CONSTRAINT FK_ORDERS_TO_ORDER_ITEMS
                                 FOREIGN KEY (order_id) REFERENCES orders (order_id),
                             CONSTRAINT FK_MENUS_TO_ORDER_ITEMS
                                 FOREIGN KEY (menu_id) REFERENCES menus (menu_id)
);

-- reviews
CREATE TABLE reviews (
                         review_id       SERIAL          NOT NULL,
                         review_content  TEXT            NOT NULL    DEFAULT '',
                         rating          SMALLINT        NOT NULL    DEFAULT 5
                             CONSTRAINT chk_reviews_rating CHECK (rating BETWEEN 1 AND 5),
                         is_analyzed     BOOLEAN         NOT NULL    DEFAULT false,
                         review_status   VARCHAR(20)                 DEFAULT 'ACTIVE',
                         created_at      TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                         order_id        INTEGER         NOT NULL,
                         CONSTRAINT PK_REVIEWS PRIMARY KEY (review_id),
                         CONSTRAINT UQ_REVIEWS_ORDER UNIQUE (order_id),
                         CONSTRAINT FK_ORDERS_TO_REVIEWS
                             FOREIGN KEY (order_id) REFERENCES orders (order_id)
);

COMMENT ON COLUMN reviews.review_content    IS '본문내용 (계약 생성 시 빈 문자열로 초기화)';
COMMENT ON COLUMN reviews.rating            IS '별점 (1~5점 정수)';
COMMENT ON COLUMN reviews.is_analyzed       IS 'AI 분석 완료 여부';
COMMENT ON COLUMN reviews.review_status     IS '가리기처리 (ACTIVE, INACTIVE)';

-- review_images
CREATE TABLE review_images (
                               review_image_id SERIAL          NOT NULL,
                               image_url       VARCHAR(500)    NOT NULL,
                               sort_order      SMALLINT        NOT NULL,
                               created_at      TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                               review_id       INTEGER         NOT NULL,
                               CONSTRAINT PK_REVIEW_IMAGES PRIMARY KEY (review_image_id),
                               CONSTRAINT FK_REVIEWS_TO_REVIEW_IMAGES
                                   FOREIGN KEY (review_id) REFERENCES reviews (review_id)
);

COMMENT ON COLUMN review_images.image_url   IS '이미지URL';
COMMENT ON COLUMN review_images.sort_order  IS '정렬순서';
COMMENT ON COLUMN review_images.created_at  IS '생성시각';

-- review_likes
CREATE TABLE review_likes (
                              review_like_id  SERIAL      NOT NULL,
                              created_at      TIMESTAMP   NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                              review_id       INTEGER     NOT NULL,
                              customer_id     INTEGER     NOT NULL,
                              order_id        INTEGER     NOT NULL,
                              CONSTRAINT PK_REVIEW_LIKES PRIMARY KEY (review_like_id),
                              CONSTRAINT UQ_REVIEW_LIKES UNIQUE (review_id, customer_id),
                              CONSTRAINT FK_REVIEWS_TO_REVIEW_LIKES
                                  FOREIGN KEY (review_id) REFERENCES reviews (review_id),
                              CONSTRAINT FK_CUSTOMER_TO_REVIEW_LIKES
                                  FOREIGN KEY (customer_id) REFERENCES customer (customer_id),
                              CONSTRAINT FK_ORDERS_TO_REVIEW_LIKES
                                  FOREIGN KEY (order_id) REFERENCES orders (order_id)
);

-- reward_transactions
CREATE TABLE reward_transactions (
                                     reward_transaction_id   SERIAL          NOT NULL,
                                     reward_type             VARCHAR(30)     NOT NULL,
                                     reward_amount           INTEGER         NOT NULL,
                                     created_at              TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                                     review_like_id          INTEGER         NOT NULL,
                                     customer_id             INTEGER         NOT NULL,
                                     review_id               INTEGER         NOT NULL,
                                     CONSTRAINT PK_REWARD_TRANSACTIONS PRIMARY KEY (reward_transaction_id),
                                     CONSTRAINT FK_REVIEW_LIKES_TO_REWARD_TRANSACTIONS
                                         FOREIGN KEY (review_like_id) REFERENCES review_likes (review_like_id),
                                     CONSTRAINT FK_CUSTOMER_TO_REWARD_TRANSACTIONS
                                         FOREIGN KEY (customer_id) REFERENCES customer (customer_id),
                                     CONSTRAINT FK_REVIEWS_TO_REWARD_TRANSACTIONS
                                         FOREIGN KEY (review_id) REFERENCES reviews (review_id)
);

COMMENT ON COLUMN reward_transactions.reward_type       IS '보상수령자유형 (REVIEWER, LIKER)';
COMMENT ON COLUMN reward_transactions.reward_amount     IS '지급된 토큰수량';
COMMENT ON COLUMN reward_transactions.created_at        IS '보상생성 시각';
COMMENT ON COLUMN reward_transactions.review_like_id    IS '보상의 원인이 된 좋아요';
COMMENT ON COLUMN reward_transactions.customer_id       IS '보상을 지급받는 고객';
COMMENT ON COLUMN reward_transactions.review_id         IS '보상의 출처인 리뷰';

-- exchanges
CREATE TABLE exchanges (
                           exchange_id     SERIAL          NOT NULL,
                           exchange_amount INTEGER         NOT NULL,
                           exchange_status VARCHAR(20)     NOT NULL    DEFAULT 'REQUESTED',
                           requested_at    TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                           processed_at    TIMESTAMP,
                           fail_reason     VARCHAR(255),
                           wallet_id       INTEGER         NOT NULL,
                           account_id      INTEGER         NOT NULL,
                           CONSTRAINT PK_EXCHANGES PRIMARY KEY (exchange_id),
                           CONSTRAINT FK_WALLETS_TO_EXCHANGES
                               FOREIGN KEY (wallet_id) REFERENCES wallets (wallet_id),
                           CONSTRAINT FK_ACCOUNTS_TO_EXCHANGES
                               FOREIGN KEY (account_id) REFERENCES accounts (account_id)
);

COMMENT ON COLUMN exchanges.exchange_amount IS '환전요청한 토큰수량';
COMMENT ON COLUMN exchanges.exchange_status IS '환전상태 (REQUESTED, COMPLETED, FAILED)';
COMMENT ON COLUMN exchanges.requested_at    IS '환전요청시각';
COMMENT ON COLUMN exchanges.processed_at    IS '환전 처리 완료 또는 실패 시각';
COMMENT ON COLUMN exchanges.fail_reason     IS '환전 실패 사유';
COMMENT ON COLUMN exchanges.wallet_id       IS '환전 요청한 사용자지갑';
COMMENT ON COLUMN exchanges.account_id      IS '환전금액이 입금될 계좌';

-- exchange_logs
CREATE TABLE exchange_logs (
                               exchange_log_id SERIAL          NOT NULL,
                               log_type        VARCHAR(20)     NOT NULL,
                               log_message     VARCHAR(255)    NOT NULL,
                               created_at      TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                               exchange_id     INTEGER         NOT NULL,
                               CONSTRAINT PK_EXCHANGE_LOGS PRIMARY KEY (exchange_log_id),
                               CONSTRAINT FK_EXCHANGES_TO_EXCHANGE_LOGS
                                   FOREIGN KEY (exchange_id) REFERENCES exchanges (exchange_id)
);

COMMENT ON COLUMN exchange_logs.log_type    IS '환전 처리 로그 유형 (REQUESTED, CHECK, DEDUCT, TRANSFER, COMPLETED, FAILED)';
COMMENT ON COLUMN exchange_logs.log_message IS '환전 처리 상세 메시지';
COMMENT ON COLUMN exchange_logs.created_at  IS '로그 생성 시각';

-- settlements
CREATE TABLE settlements (
                             settlements_id      SERIAL          NOT NULL,
                             total_reward_pool   INTEGER         NOT NULL,
                             reward_paid         INTEGER         NOT NULL,
                             reward_refunded     INTEGER         NOT NULL,
                             settled_at          TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                             account_no          VARCHAR(20),
                             bank_code           VARCHAR(3),
                             status              VARCHAR(20),
                             created_at          TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                             updated_at          TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                             order_id            INTEGER         NOT NULL,
                             CONSTRAINT PK_SETTLEMENTS PRIMARY KEY (settlements_id),
                             CONSTRAINT UQ_SETTLEMENTS_ORDER UNIQUE (order_id),
                             CONSTRAINT FK_ORDERS_TO_SETTLEMENTS
                                 FOREIGN KEY (order_id) REFERENCES orders (order_id)
);

COMMENT ON COLUMN settlements.total_reward_pool IS '주문 발생시 생성된 총 보상토큰';
COMMENT ON COLUMN settlements.reward_paid       IS 'reward_transactions 합계';
COMMENT ON COLUMN settlements.reward_refunded   IS '사업자에게 반환되는 보상토큰량';
COMMENT ON COLUMN settlements.settled_at        IS '사업자 대상 주문보상 정산완료시각';
COMMENT ON COLUMN settlements.account_no        IS '계좌번호';
COMMENT ON COLUMN settlements.bank_code         IS '은행코드';
COMMENT ON COLUMN settlements.status            IS '정산상태';
COMMENT ON COLUMN settlements.created_at        IS '생성시각';
COMMENT ON COLUMN settlements.updated_at        IS '수정시각';
COMMENT ON COLUMN settlements.order_id          IS '주문 하나당 정산 1건';

-- blockchain_transactions
CREATE TABLE blockchain_transactions (
                                         blockchain_transaction_id   SERIAL          NOT NULL,
                                         tx_hash                     VARCHAR(66)     NOT NULL,
                                         contract_address            VARCHAR(42)     NOT NULL,
                                         tx_type                     VARCHAR(30)     NOT NULL,
                                         reference_id                INTEGER         NOT NULL,
                                         created_at                  TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                                         CONSTRAINT PK_BLOCKCHAIN_TRANSACTIONS PRIMARY KEY (blockchain_transaction_id),
                                         CONSTRAINT UQ_BLOCKCHAIN_TX_HASH UNIQUE (tx_hash)
);

COMMENT ON COLUMN blockchain_transactions.tx_hash           IS '블록체인에 기록된 실제 트랜잭션 해시';
COMMENT ON COLUMN blockchain_transactions.contract_address  IS '호출된 스마트컨트랙트 주소';
COMMENT ON COLUMN blockchain_transactions.tx_type           IS '블록체인 거래 유형 (REVIEW_CONTRACT, REWARD_TRANSFER, TOKEN_BURN)';
COMMENT ON COLUMN blockchain_transactions.reference_id      IS '연결되는 서비스 엔티티의 기본키 값';
COMMENT ON COLUMN blockchain_transactions.created_at        IS '블록체인 거래기록 생성시각';

-- idempotency_keys
CREATE TABLE idempotency_keys (
                                  idempotency_key VARCHAR(100)    NOT NULL,
                                  request_type    VARCHAR(30)     NOT NULL,
                                  reference_id    INTEGER         NOT NULL,
                                  created_at      TIMESTAMP       NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                                  CONSTRAINT PK_IDEMPOTENCY_KEYS PRIMARY KEY (idempotency_key)
);

COMMENT ON COLUMN idempotency_keys.idempotency_key  IS '동일요청 중복처리를 방지하기 위한 고유키';
COMMENT ON COLUMN idempotency_keys.request_type     IS '요청종류 (REVIEW_CONTRACT_SUBMIT, REWARD_PAY, EXCHANGE_REQUEST)';
COMMENT ON COLUMN idempotency_keys.reference_id     IS '요청과 연결되는 서비스 엔티티의 기본키 값';
COMMENT ON COLUMN idempotency_keys.created_at       IS '생성시각';

-- store_ai_report
CREATE TABLE store_ai_report (
                                 report_id               SERIAL      NOT NULL,
                                 consumer_report         JSONB       NOT NULL    DEFAULT '{}',
                                 owner_report            JSONB       NOT NULL    DEFAULT '{}',
                                 analysis_mode           VARCHAR(20) NOT NULL    DEFAULT 'LIGHT',
                                 created_at              TIMESTAMP   NOT NULL    DEFAULT CURRENT_TIMESTAMP,
                                 review_count            INTEGER     NOT NULL,
                                 last_analyzed_review_id INTEGER     NOT NULL,
                                 store_id                INTEGER     NOT NULL,
                                 CONSTRAINT PK_STORE_AI_REPORT PRIMARY KEY (report_id),
                                 CONSTRAINT FK_STORES_TO_STORE_AI_REPORT
                                     FOREIGN KEY (store_id) REFERENCES stores (store_id)
);

COMMENT ON COLUMN store_ai_report.analysis_mode IS '리포트 생성방식 (LIGHT, CLUSTERING)';

-- review_analysis_detail
CREATE TABLE review_analysis_detail (
                                        review_id   INTEGER NOT NULL,
                                        result      JSONB   NOT NULL,
                                        CONSTRAINT PK_REVIEW_ANALYSIS_DETAIL PRIMARY KEY (review_id),
                                        CONSTRAINT FK_REVIEWS_TO_REVIEW_ANALYSIS_DETAIL
                                            FOREIGN KEY (review_id) REFERENCES reviews (review_id)
);
