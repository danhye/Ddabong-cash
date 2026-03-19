import pathlib
base=pathlib.Path(r'c:/SSAFY/A108/S14P21A108/backend')

items=[
    ('src/main/java/com/yourteam/yourproject/global/config',['JpaConfig','QueryDslConfig','RedisConfig','SecurityConfig','SwaggerConfig','WebConfig','Web3jConfig']),
    ('src/main/java/com/yourteam/yourproject/global/auth',['CustomUserDetails','CustomUserDetailsService','JwtAuthenticationFilter','JwtTokenProvider','SecurityUtils']),
    ('src/main/java/com/yourteam/yourproject/global/error',['ErrorCode','BusinessException','GlobalExceptionHandler']),
    ('src/main/java/com/yourteam/yourproject/global/common/entity',['BaseTimeEntity']),
    ('src/main/java/com/yourteam/yourproject/global/common/response',['ApiResponse','SliceResponse']),
    ('src/main/java/com/yourteam/yourproject/global/common/pagination',['PageRequestDto']),
    ('src/main/java/com/yourteam/yourproject/global/common/util',['DateTimeUtils','HashUtils','MaskingUtils','TokenCalculator']),
    ('src/main/java/com/yourteam/yourproject/global/common/enums',['UserRole','SortDirection']),
    ('src/main/java/com/yourteam/yourproject/domain/auth/controller',['AuthController']),
    ('src/main/java/com/yourteam/yourproject/domain/auth/service',['AuthService','RefreshTokenService']),
    ('src/main/java/com/yourteam/yourproject/domain/auth/dto',['LoginRequest','SignUpRequest','TokenRefreshRequest','AuthResponse']),
    ('src/main/java/com/yourteam/yourproject/domain/auth/facade',['AuthFacade']),
    ('src/main/java/com/yourteam/yourproject/domain/user/controller',['UserController']),
    ('src/main/java/com/yourteam/yourproject/domain/user/service',['UserService']),
    ('src/main/java/com/yourteam/yourproject/domain/user/repository',['UserRepository']),
    ('src/main/java/com/yourteam/yourproject/domain/user/entity',['User','UserStatus']),
    ('src/main/java/com/yourteam/yourproject/domain/user/dto',['UpdateUserRequest','UserResponse']),
    ('src/main/java/com/yourteam/yourproject/domain/customer/controller',['CustomerProfileController']),
    ('src/main/java/com/yourteam/yourproject/domain/customer/service',['CustomerProfileService']),
    ('src/main/java/com/yourteam/yourproject/domain/customer/repository',['CustomerProfileRepository']),
    ('src/main/java/com/yourteam/yourproject/domain/customer/entity',['CustomerProfile']),
    ('src/main/java/com/yourteam/yourproject/domain/customer/dto',['CreateCustomerProfileRequest','UpdateCustomerProfileRequest','CustomerProfileResponse']),
    ('src/main/java/com/yourteam/yourproject/domain/business/controller',['BusinessProfileController']),
    ('src/main/java/com/yourteam/yourproject/domain/business/service',['BusinessProfileService']),
    ('src/main/java/com/yourteam/yourproject/domain/business/repository',['BusinessProfileRepository']),
    ('src/main/java/com/yourteam/yourproject/domain/business/entity',['BusinessProfile']),
    ('src/main/java/com/yourteam/yourproject/domain/business/dto',['CreateBusinessProfileRequest','UpdateBusinessProfileRequest','BusinessProfileResponse']),
    ('src/main/java/com/yourteam/yourproject/domain/store/controller',['StoreController','MenuController']),
    ('src/main/java/com/yourteam/yourproject/domain/store/service',['StoreService','MenuService']),
    ('src/main/java/com/yourteam/yourproject/domain/store/repository',['StoreRepository','MenuRepository']),
    ('src/main/java/com/yourteam/yourproject/domain/store/entity',['Store','Menu','StoreStatus','MenuStatus','AnalysisMode']),
    ('src/main/java/com/yourteam/yourproject/domain/store/dto',['CreateStoreRequest','UpdateStoreRequest','StoreResponse','CreateMenuRequest','UpdateMenuRequest','MenuResponse']),
    ('src/main/java/com/yourteam/yourproject/domain/order/controller',['OrderController']),
    ('src/main/java/com/yourteam/yourproject/domain/order/service',['OrderService','OrderCommandService','OrderQueryService']),
    ('src/main/java/com/yourteam/yourproject/domain/order/repository',['OrderRepository','OrderItemRepository']),
    ('src/main/java/com/yourteam/yourproject/domain/order/entity',['Order','OrderItem','OrderStatus']),
    ('src/main/java/com/yourteam/yourproject/domain/order/dto',['CreateOrderRequest','OrderItemRequest','UpdateOrderStatusRequest','OrderResponse']),
    ('src/main/java/com/yourteam/yourproject/domain/review/controller',['ReviewController','ReviewLikeController']),
    ('src/main/java/com/yourteam/yourproject/domain/review/service',['ReviewService','ReviewLikeService','ReviewAnalysisService']),
    ('src/main/java/com/yourteam/yourproject/domain/review/repository',['ReviewRepository','ReviewLikeRepository','ReviewAnalysisVectorRepository','ReviewAnalysisDetailRepository']),
    ('src/main/java/com/yourteam/yourproject/domain/review/entity',['Review','ReviewLike','ReviewAnalysisVector','ReviewAnalysisDetail']),
    ('src/main/java/com/yourteam/yourproject/domain/review/dto',['CreateReviewRequest','CreateReviewLikeRequest','ReviewResponse','ReviewAnalysisResponse']),
    ('src/main/java/com/yourteam/yourproject/domain/reward/controller',['RewardController']),
    ('src/main/java/com/yourteam/yourproject/domain/reward/service',['RewardService','RewardPolicyService']),
    ('src/main/java/com/yourteam/yourproject/domain/reward/repository',['RewardTransactionRepository']),
    ('src/main/java/com/yourteam/yourproject/domain/reward/entity',['RewardTransaction','RewardType']),
    ('src/main/java/com/yourteam/yourproject/domain/reward/dto',['RewardTransactionResponse','RewardPreviewResponse']),
    ('src/main/java/com/yourteam/yourproject/domain/settlement/controller',['SettlementController']),
    ('src/main/java/com/yourteam/yourproject/domain/settlement/service',['SettlementService']),
    ('src/main/java/com/yourteam/yourproject/domain/settlement/repository',['SettlementRepository']),
    ('src/main/java/com/yourteam/yourproject/domain/settlement/entity',['Settlement']),
    ('src/main/java/com/yourteam/yourproject/domain/settlement/dto',['SettlementResponse','SettlementSummaryResponse']),
    ('src/main/java/com/yourteam/yourproject/domain/wallet/controller',['WalletController']),
    ('src/main/java/com/yourteam/yourproject/domain/wallet/service',['WalletService']),
    ('src/main/java/com/yourteam/yourproject/domain/wallet/repository',['WalletRepository']),
    ('src/main/java/com/yourteam/yourproject/domain/wallet/entity',['Wallet']),
    ('src/main/java/com/yourteam/yourproject/domain/wallet/dto',['WalletResponse','WalletBalanceResponse']),
    ('src/main/java/com/yourteam/yourproject/domain/account/controller',['AccountController']),
    ('src/main/java/com/yourteam/yourproject/domain/account/service',['AccountService']),
    ('src/main/java/com/yourteam/yourproject/domain/account/repository',['AccountRepository']),
    ('src/main/java/com/yourteam/yourproject/domain/account/entity',['Account']),
    ('src/main/java/com/yourteam/yourproject/domain/account/dto',['CreateAccountRequest','UpdateAccountRequest','AccountResponse']),
    ('src/main/java/com/yourteam/yourproject/domain/exchange/controller',['ExchangeController']),
    ('src/main/java/com/yourteam/yourproject/domain/exchange/service',['ExchangeService','ExchangeFacade']),
    ('src/main/java/com/yourteam/yourproject/domain/exchange/repository',['ExchangeRepository']),
    ('src/main/java/com/yourteam/yourproject/domain/exchange/entity',['Exchange']),
    ('src/main/java/com/yourteam/yourproject/domain/exchange/dto',['CreateExchangeRequest','ExchangeResponse']),
    ('src/main/java/com/yourteam/yourproject/domain/blockchain/controller',['BlockchainController']),
    ('src/main/java/com/yourteam/yourproject/domain/blockchain/service',['BlockchainService','ContractService','IdempotencyService']),
    ('src/main/java/com/yourteam/yourproject/domain/blockchain/repository',['BlockchainTransactionRepository','IdempotencyKeyRepository']),
    ('src/main/java/com/yourteam/yourproject/domain/blockchain/entity',['BlockchainTransaction','IdempotencyKey','TxType','RequestType']),
    ('src/main/java/com/yourteam/yourproject/domain/blockchain/dto',['BlockchainTransactionResponse','SubmitContractRequest']),
    ('src/main/java/com/yourteam/yourproject/domain/report/controller',['ReportController']),
    ('src/main/java/com/yourteam/yourproject/domain/report/service',['ReportService']),
    ('src/main/java/com/yourteam/yourproject/domain/report/repository',['StoreAiReportRepository']),
    ('src/main/java/com/yourteam/yourproject/domain/report/entity',['StoreAiReport']),
    ('src/main/java/com/yourteam/yourproject/domain/report/dto',['StoreAiReportResponse','ReportSummaryResponse']),
    ('src/main/java/com/yourteam/yourproject/infra/ai',['AiFastApiClient']),
    ('src/main/java/com/yourteam/yourproject/infra/ai/dto',['AiReportRequest','AiReportResponse']),
    ('src/main/java/com/yourteam/yourproject/infra/ai/config',['AiClientConfig']),
    ('src/main/java/com/yourteam/yourproject/infra/blockchain',['EthereumTransactionManager','ReviewRewardContract']),
    ('src/main/java/com/yourteam/yourproject/infra/blockchain/dto',['TransactionReceiptResponse']),
    ('src/main/java/com/yourteam/yourproject/infra/redis',['RedisService','RefreshTokenRepository','CacheKeyGenerator']),
    ('src/main/java/com/yourteam/yourproject/infra/persistence',['JsonbConfig','PgVectorConfig','PostgreSqlFunctionRepository']),
    ('src/main/java/com/yourteam/yourproject/batch/settlement',['SettlementBatchJob','SettlementBatchService']),
    ('src/main/java/com/yourteam/yourproject/batch/report',['ReportBatchJob','ReportBatchService']),
    ('src/main/java/com/yourteam/yourproject/batch/reward',['RewardSyncBatchJob','RewardSyncBatchService'])
]

for dirpath, classes in items:
    path = base / pathlib.Path(dirpath)
    path.mkdir(parents=True, exist_ok=True)
    for cl in classes:
        filename = path / (cl + '.java')
        if filename.exists():
            continue
        pkg = 'com.yourteam.yourproject.' + pathlib.Path('/'.join(pathlib.Path(dirpath).parts[5:])).as_posix().replace('/','.')
        if pkg.endswith('.'):
            pkg = 'com.yourteam.yourproject'
        if cl.endswith('Repository'):
            content = f'package {pkg};\npublic interface {cl} {{}}\n'
        elif cl in ['UserRole','SortDirection','StoreStatus','MenuStatus','AnalysisMode','OrderStatus','TxType','RequestType','UserStatus','RewardType']:
            content = f'package {pkg};\npublic enum {cl} {{}}\n'
        elif cl.endswith('Exception'):
            content = f'package {pkg};\npublic class {cl} extends RuntimeException {{}}\n'
        else:
            content = f'package {pkg};\npublic class {cl} {{}}\n'
        filename.write_text(content, encoding='utf-8')

print('done')
