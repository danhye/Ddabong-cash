# 🍗 따봉캐시 (DdaBong Cash)

> **블록체인 기반 리뷰 계약 서비스** — 점주는 리뷰를 약속받고, 고객은 보상을 현금으로 받으며, 블록체인으로 투명하게 관리되는 고객과 점주가 모두 만족하는 리뷰계약 서비스

---

## 📌 프로젝트 소개

배달 시장은 2017년 **2조 7천억 원**에서 2022년 **26조 원**으로 꾸준히 성장하고 있습니다.

그 속에서 많은 가게 점주들이 이른바 **'리뷰 먹튀'** — 리뷰 이벤트에 참여 신청해놓고 리뷰를 작성하지 않는 문제 — 로 고통받고 있습니다.

**따봉캐시**는 이 문제를 블록체인 기술로 해결합니다.

- 🤝 **점주들은** 리뷰를 약속 받고
- 💰 **고객들은** 보상을 현금으로 지급받으며
- 🔗 **블록체인으로** 투명하게 관리되는

**상생형 리뷰 계약 서비스**입니다.

---

## 🚀 주요 기능

### 🔗 리뷰 이벤트 계약
고객이 주문 시 리뷰 이벤트 참여에 동의하는 순간, 단순한 약속이 아닌 **블록체인 스마트 컨트랙트 거래**로 기록됩니다.

```
리뷰이벤트 참여 체크 ✓  →  블록체인 거래 생성!
```

### 💎 보상금액 토큰으로 관리
```
배달 완료 → 결제금액 → 플랫폼 계좌
              보상금  → 플랫폼 블록체인 지갑 (현금 → 블록체인 토큰으로 전환하여 관리)
```

### ❤️ 좋아요 기반 리워드 증정
| 행동 | 리워드 |
|------|--------|
| 좋아요 클릭 시 | **20%** 리워드 지급 |
| 좋아요 받을 시 | **80%** 리워드 지급 |

보상 기준이 좋아요이므로 자연스럽게 **리뷰 퀄리티 상승** 유도

### 🏪 점주 페이지 제공
| 기능 | 설명 |
|------|------|
| 가게 관리 | 가게 정보 등록 및 수정 |
| 메뉴 관리 | 메뉴 등록 / 수정 / 품절 처리 |
| 정산 관리 | 리워드 정산 내역 확인 |
| AI 리뷰 분석 | 가게 리뷰를 AI가 분석하여 인사이트 제공 |

### 🤖 AI 리뷰 분석
리뷰 데이터를 4단계로 분석하여 점주와 고객 모두에게 인사이트 제공

```
1단계  사용자 리뷰 입력
  ↓
2단계  LLM 분석 (gpt-4o-mini)
       ① 긍정/부정 수치 계산 (리뷰 전체 분위기를 -1.0 ~ +1.0 숫자로 변환)
       ② 카테고리 분류 [맛/양/위생/서비스/배달] + 강도
       ③ 키워드 / 상황 태그 추출 (#야식추천 #친구와함께 등)
  ↓
3단계  HDBSCAN 클러스터링
       ① 임베딩 텍스트 조합
       ② TEXT-EMBEDDING-3-LARGE 벡터화
       ③ HDBSCAN으로 군집화
  ↓
4단계  리포트 생성 (점주용 / 고객용)
       점주용: ① 카테고리별 지표  ② 저언급 카테고리  ③ LLM 한 줄 요약
       고객용: ① 키워드 랭킹  ② 카테고리 기반 키워드 태그  ③ 상황태그
```

---

## 🛠 기술 스택

### Frontend
![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)

### Backend
![Spring Boot](https://img.shields.io/badge/Spring_Boot-6DB33F?style=flat-square&logo=springboot&logoColor=white)
![Java](https://img.shields.io/badge/Java-007396?style=flat-square&logo=openjdk&logoColor=white)
![Spring Security](https://img.shields.io/badge/Spring_Security-6DB33F?style=flat-square&logo=springsecurity&logoColor=white)

### Database
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=flat-square&logo=postgresql&logoColor=white)
![Redis](https://img.shields.io/badge/Redis-DC382D?style=flat-square&logo=redis&logoColor=white)

### Blockchain
![Ethereum](https://img.shields.io/badge/Ethereum_Sepolia-3C3C3D?style=flat-square&logo=ethereum&logoColor=white)
![Solidity](https://img.shields.io/badge/Solidity-363636?style=flat-square&logo=solidity&logoColor=white)
![Web3j](https://img.shields.io/badge/Web3j-F16822?style=flat-square)

### AI
![Python](https://img.shields.io/badge/Python-3776AB?style=flat-square&logo=python&logoColor=white)
![FastAPI](https://img.shields.io/badge/FastAPI-009688?style=flat-square&logo=fastapi&logoColor=white)
![OpenAI](https://img.shields.io/badge/OpenAI_GPT--4o--mini-412991?style=flat-square&logo=openai&logoColor=white)

### Infra
![Docker](https://img.shields.io/badge/Docker-2496ED?style=flat-square&logo=docker&logoColor=white)
![Nginx](https://img.shields.io/badge/Nginx-009639?style=flat-square&logo=nginx&logoColor=white)
![Jenkins](https://img.shields.io/badge/Jenkins-D24939?style=flat-square&logo=jenkins&logoColor=white)
![AWS EC2](https://img.shields.io/badge/AWS_EC2-FF9900?style=flat-square&logo=amazonaws&logoColor=white)

---

## ⚙️ 핵심 기술

### 🔗 블록체인 (BlockChain)
| 기술 | 설명 |
|------|------|
| **On-chain Review Ledger** | 리뷰 고유 메타데이터를 이더리움 테스트넷에 영구 기록하여 리뷰 조작 방지 |
| **Smart Contract Token Economy** | ERC-20 기반 자체 토큰을 활용한 실시간 보상 분배 토큰 생태계 구축 |
| **Idempotent Transaction Manager** | 멱등성 키 + Redis 분산 락으로 블록체인 트랜잭션 중복 발생 방지 |

### 💳 금융 (Finance)
| 기술 | 설명 |
|------|------|
| **SSAFY Financial API** | SSAFY 금융 API 연동, 1원 계좌 인증 및 실시간 이체 기능 구현 |
| **Token-Cash Exchange System** | 토큰 → 현금 환전 요청 시 온체인에서 토큰 소각 후 사용자 계좌로 현금 입금 정산 |
| **Escrow Service** | 주문 금액 중 일부를 보상금으로 플랫폼 계좌에 일시 예치, 이벤트 종료 시 매일 자정 사업자에게 남은 금액 자동 정산 (Batch Schedule) |

### 🔐 보안 & 인프라 (Security & Infra)
| 기술 | 설명 |
|------|------|
| **Server-side Wallet Management** | 서버에서 지갑 자동 생성, AES-256 양방향 암호화로 개인키 관리 |
| **Dockerized Environment** | PostgreSQL, Redis, Spring Boot 등 전체 스택 도커라이징으로 개발·배포 환경 일관성 유지 |



---

## 🌟 기대 효과

| 효과 | 설명 |
|------|------|
| 🔒 **투명한 서비스** | 블록체인 기반 리뷰 약속 및 거래 내역 관리로 조작 불가능한 투명한 서비스 |
| ❤️ **리뷰 퀄리티 상승** | 보상 기준 = 좋아요로 자연스럽게 질 높은 리뷰 작성 유도 |
| 🌱 **건강한 리뷰 문화 형성** | 고객과 점주 모두가 만족하는 상생형 리뷰 생태계 구축 |

---

## 👨‍👩‍👧‍👦 팀원 소개

| 이름 | 역할 |
|------|------|
| 이수지 | 팀장 / Infra |
| 손지민 | Backend |
| 안효성 | Frontend |
| 이단혜 | AI |
| 허진혁 | BlockChain |
