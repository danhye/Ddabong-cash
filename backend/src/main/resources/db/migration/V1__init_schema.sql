-- init schema
export interface RewardTransactions {
  reward_transaction_id: any; // PK / serial
  reward_type: string; // 보상수령자유형 (REVIEWER, LIKER) / varchar(30)
  reward_amount: number; // 지급된 토큰수량 / integer
  created_at: Date; // 보상생성 시각 / timestamp
  customer_profile_id: number; // FK / 보상을 지급받는 소비자 / integer
  review_like_id: number; // FK / 보상의 원인이 된 좋아요 / integer
}

export interface StoreAiReport {
  report_id: any; // PK / serial
  consumer_report: any; // jsonb
  owner_report: any; // jsonb
  analysis_mode: string; // 리포트 생성방식(LIGHT, CLUSTERING) / varchar(20)
  created_at: Date; // timestamp
  store_id: number; // FK / integer
}

export interface BlockchainTransactions {
  blockchain_transaction_id: any; // PK / serial
  tx_hash: string; // 블록체인에 기록된 실제 트랜잭션 해시 / varchar(66)
  contract_address: string; // 호출된 스마트컨트랙트 주소 / varchar(42)
  tx_type: string; // 블록체인 거래 유형 (REVIEW_CONTRACT, REWARD_TRANSFER, TOKEN_BURN) / varchar(30)
  reference_id: number; // 연결되는 서비스 엔티티의 기본키 값(review_id / reward_transaction_id, exchange_id) / integer
  created_at: Date; // 블록체인 거래기록 생성시각 / timestamp
}

export interface Reviews {
  review_id: any; // PK / serial
  review_content: string; // 본문내용 / text
  is_analyzed: boolean; // boolean
  created_at: Date; // timestamp
  updated_at: Date; // timestamp
  order_id: number; // FK / integer
  customer_profile_id: number; // FK / integer
}

export interface IdempotencyKeys {
  idempotency_key: string; // PK / 동일요청 중복처리를 방지하기 위한 고유키 / varchar(100)
  request_type: string; // 요청종류(REVIEW_CONTRACT_SUBMIT, REWARD_PAY, EXCHANGE_REQUEST) / varchar(30)
  reference_id: number; // 요청과 연결되는 서비스 엔티티의 기본키 값 / integer
  created_at: Date; // 생성시각 / timestamp
}

export interface BusinessProfiles {
  business_profile_id: any; // PK / serial
  business_number: string; // 사업자등록번호 / char(10)
  owner_name: string; // 사업자명 / varchar(100)
  created_at: Date; // 생성시각 / timestamp
  updated_at: Date; // 수정시각 / timestamp
  user_id: number; // FK / integer
}

export interface Accounts {
  account_id: any; // PK / serial
  bank_code: string; // 은행식별코드 / char(3)
  account_number: string; // 계좌번호 / varchar(30)
  account_holder_name: string; // 계좌 예금주 이름 / varchar(50)
  created_at: Date; // 등록시각 / timestamp
  updated_at: Date; // 수정시각 / timestamp
  user_id: number; // FK / integer
}

export interface Settlements {
  settlements_id: any; // PK / serial
  total_reward_pool: number; // 주문 발생시 생성된 총 보상토큰 / integer
  reward_paid: number; // reward_transactions 합계 / integer
  reward_refunded: number; // 사업자에게 반환되는 보상토큰량 / integer
  settled_at: Date; // 사업자 대상 주문보상 정산완료시각 / timestamp
  order_id: number; // FK / 주문 하나당 정산 한번 / integer
}

export interface Orders {
  order_id: any; // PK / serial
  order_amount: number; // 주문총액(원 단위) / integer
  order_status: string; // 주문상태 (CREATED, DELIVERED, CANCELLED) / varchar(20)
  review_contract_agreed: any; // 리뷰이벤트 동의 여부 / booelean
  delivered_at: Date | null; // 배달완료시각 / timestamp
  reward_pool: number; // 주문시점에 확정된 보상금 / integer
  like_quota: number; // 리뷰작성자가 사용할 수 있는 좋아요 권한수 floor(order_amount / 10000) / smallint
  created_at: Date; // 생성시각 / timestamp
  updated_at: Date; // 수정시각 / timestamp
  customer_profile_id: number; // FK / 주문한 사용자 / integer
  store_id: number; // FK / 주문한 가게 / integer
}

export interface ReviewLikes {
  review_like_id: any; // PK / serial
  created_at: Date; // timestamp
  review_id: number; // FK / integer
  customer_profile_id: number; // FK / integer
}

export interface Exchanges {
  exchange_id: any; // PK / serial
  exchange_amount: number; // 환전요청한 토큰수량 / integer
  requested_at: Date; // 환전요청시각 / timestamp
  wallet_id: number; // FK / 환전 요청한 사용자지갑 / integer
  account_id: number; // FK / 환전금액이 입금될 게좌 / integer
}

export interface Users {
  user_id: any; // PK / serial
  email: string; // 로그인아이디 / varchar(255)
  password_hash: string; // 암호화된 비밀번호 / char(64)
  user_status: string; // 계정 상태값 (ACTIVE, INACTIVE) / varchar(20)
  last_login_at: Date | null; // 마지막 로그인 시간 / timestamp
  created_at: Date; // 생성시각 / timestamp
  updated_at: Date; // 수정시각 / timestamp
}

export interface ReviewAnalysisVector {
  review_id: number; // FK / integer
  embedding: any | null; // vector(1536)
  cluster_id: number; // 군집ID, -1은 어디에도 속하지 않음을 의미 / integer
}

export interface Wallets {
  wallet_id: any; // PK / serial
  wallet_address: string; // 사용자의 온체인 지갑주소 / varchar(42)
  balance: number; // 현재 사용가능한 토큰잔액 / integer
  created_at: Date; // 생성시각 / timestamp
  updated_at: Date; // 수정시각 / timestamp
  user_id: number; // FK / integer
}

export interface Menus {
  menu_id: any; // PK / serial
  menu_name: string; // 메뉴명 / varchar(100)
  price: number; // 메뉴가격(원 단위) / integer
  menu_status: string; // 판매상태(SALE, STOP) / varchar(20)
  created_at: Date; // 생성시각 / timestamp
  updated_at: Date; // 수정시각 / timestamp
  store_id: number; // FK / integer
}

export interface CustomerProfiles {
  customer_profile_id: any; // PK / serial
  nickname: string; // 사용자 닉네임 / varchar(50)
  customer_phone: string; // 사용자 연락처 / varchar(20)
  default_address: string; // 기본주소 / varchar(255)
  detail_address: string | null; // 상세주소 / varchar(255)
  created_at: Date; // 생성시각 / timestamp
  updated_at: Date; // 수정시각 / timestamp
  user_id: number; // FK / integer
}

export interface OrderItems {
  order_item_id: any; // PK / serial
  quantity: number; // smallint
  created_at: Date; // timestamp
  updated_at: Date; // timestamp
  order_id: number; // FK / integer
  menu_id: number; // FK / integer
}

export interface ReviewAnalysisDetail {
  review_id: number; // FK / integer
  result: any; // jsonb
}

export interface Stores {
  store_id: any; // PK / serial
  store_name: string; // 상호명 / varchar(100)
  store_phone: string; // 가게 연락처 / varchar(20)
  store_default_address: string; // 가게 기본주소 / varchar(255)
  store_detail_address: string | null; // 가게 상세주소 / varchar(255)
  store_status: string; // 가게상태 (OPEN, CLOSED) / varchar(20)
  store_reward_amount: number; // 주문금액 1만원당 적용되는 보상토큰량 / integer
  store_analysis_mode: string; // 현재 기본 설정값(LIGHT, CLUSTERING) / varchar(20)
  created_at: Date; // 생성시각 / timestamp
  updated_at: Date; // 수정시각 / timestamp
  business_profile_id: number; // FK / integer
}
