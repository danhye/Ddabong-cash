package com.ssafy.a108.domain.blockchain;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.ssafy.a108.domain.blockchain.entity.BlockchainTransaction;
import com.ssafy.a108.domain.blockchain.entity.BlockchainTxType;
import com.ssafy.a108.domain.blockchain.service.BlockchainService;
import com.ssafy.a108.domain.business.entity.Business;
import com.ssafy.a108.domain.order.entity.Order;
import com.ssafy.a108.domain.review.entity.Review;
import com.ssafy.a108.domain.store.entity.Store;
import com.ssafy.a108.domain.store.entity.StoreAnalysisMode;
import com.ssafy.a108.domain.user.entity.Customer;
import com.ssafy.a108.domain.user.entity.User;
import com.ssafy.a108.infra.redis.RedisRepository;
import com.ssafy.a108.infra.redis.RedisService;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.SignatureAlgorithm;
import io.jsonwebtoken.security.Keys;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.web.client.RestTemplate;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.context.annotation.Primary;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.TestPropertySource;
import org.springframework.transaction.support.TransactionTemplate;
import org.mockito.Mockito;

import java.nio.charset.StandardCharsets;
import java.time.Duration;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;

@ActiveProfiles("local")
@TestPropertySource(properties = {
        "web3.rpc-url=http://localhost:8545",
        "web3.private-key=0x0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef",
        "web3.contract.review-ledger-address=0x0000000000000000000000000000000000000000",
        "spring.datasource.url=jdbc:postgresql://localhost:5432/a108",
        "spring.datasource.username=postgres",
        "spring.datasource.password=${DB_PASSWORD:ddabong14}",
        "spring.datasource.driver-class-name=org.postgresql.Driver",
        "spring.jpa.database-platform=org.hibernate.dialect.PostgreSQLDialect",
        "spring.jpa.hibernate.ddl-auto=create",
        "spring.flyway.enabled=false"
})
@Import(ContractApiFunctionalTest.TestConfig.class)
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class ContractApiFunctionalTest {

    @Autowired
    private EntityManager entityManager;

    @Autowired
    private JdbcTemplate jdbcTemplate;

    @Autowired
    private TransactionTemplate transactionTemplate;

    @Autowired
    private RestTemplate restTemplate;

    @Autowired
    private ObjectMapper objectMapper;

    @Value("${jwt.secret}")
    private String jwtSecret;

    @LocalServerPort
    private int port;

    private Integer customerUserId;
    private Integer businessUserId;
    private Integer storeId;
    private Integer reviewId;
    private Integer orderIdForCreate;

    @BeforeEach
    void setup() {
        transactionTemplate.execute(status -> {
            truncateTables();
            seedData();
            return null;
        });
    }

    @Test
    void getCustomerReviewContracts() throws Exception {
        String token = createToken(customerUserId);

        ResponseEntity<String> response = exchange(
                "/api/contracts?page=0&size=20",
                HttpMethod.GET,
                token,
                null
        );
        JsonNode root = objectMapper.readTree(response.getBody());
        assertEquals(200, response.getStatusCode().value());
        assertEquals("SUCCESS", root.path("code").asText());
        assertEquals(1, root.path("data").path("totalCount").asInt());
        assertEquals(reviewId.intValue(),
                root.path("data").path("contracts").get(0).path("contractId").asInt());
        assertEquals("Tasty Chicken",
                root.path("data").path("contracts").get(0).path("storeName").asText());
    }

    @Test
    void getReviewContractDetail() throws Exception {
        String token = createToken(customerUserId);

        ResponseEntity<String> response = exchange(
                "/api/contracts/" + reviewId,
                HttpMethod.GET,
                token,
                null
        );
        JsonNode root = objectMapper.readTree(response.getBody());
        assertEquals(200, response.getStatusCode().value());
        assertEquals("SUCCESS", root.path("code").asText());
        assertEquals(reviewId.intValue(), root.path("data").path("contractId").asInt());
        assertEquals("Tasty Chicken", root.path("data").path("storeName").asText());
        assertEquals("ACTIVE", root.path("data").path("reviewStatus").asText());
        assertTrue(root.path("data").path("isWritten").asBoolean());
    }

    @Test
    void getStoreReviewContracts() throws Exception {
        String token = createToken(businessUserId);

        ResponseEntity<String> response = exchange(
                "/api/contracts/stores/" + storeId + "?page=0&size=20",
                HttpMethod.GET,
                token,
                null
        );
        JsonNode root = objectMapper.readTree(response.getBody());
        assertEquals(200, response.getStatusCode().value());
        assertEquals("SUCCESS", root.path("code").asText());
        assertEquals(storeId.intValue(), root.path("data").path("storeId").asInt());
        assertEquals("Gildong",
                root.path("data").path("contracts").get(0).path("customerNickname").asText());
    }

    @Test
    void getReviewContractOnchainInfo() throws Exception {
        String token = createToken(customerUserId);

        ResponseEntity<String> response = exchange(
                "/api/contracts/" + reviewId + "/onchain",
                HttpMethod.GET,
                token,
                null
        );
        JsonNode root = objectMapper.readTree(response.getBody());
        assertEquals(200, response.getStatusCode().value());
        assertEquals("SUCCESS", root.path("code").asText());
        assertEquals(reviewId.intValue(), root.path("data").path("contractId").asInt());
        assertEquals("REVIEW_CONTRACT", root.path("data").path("txType").asText());
        assertTrue(root.path("data").path("txHash").asText().startsWith("0x"));
    }

    @Test
    void createReviewContract() throws Exception {
        String token = createToken(customerUserId);

        String body = "{\"orderId\": " + orderIdForCreate + "}";
        ResponseEntity<String> response = exchange(
                "/api/contracts",
                HttpMethod.POST,
                token,
                body,
                "Idempotency-Key",
                "idem-" + java.util.UUID.randomUUID()
        );
        JsonNode root = objectMapper.readTree(response.getBody());
        assertEquals(201, response.getStatusCode().value());
        assertEquals("SUCCESS", root.path("code").asText());
        assertEquals(orderIdForCreate.intValue(), root.path("data").path("orderId").asInt());
        assertTrue(root.path("data").path("blockchainTxHash").asText().startsWith("0xfeed"));
    }

    private void truncateTables() {
        jdbcTemplate.execute("TRUNCATE TABLE blockchain_transactions, idempotency_keys, reviews, orders, stores, business, customer, users RESTART IDENTITY CASCADE");
    }

    private void seedData() {
        User customerUser = User.builder()
                .email("customer@test.com")
                .name("Customer")
                .passwordHash("hash")
                .build();
        entityManager.persist(customerUser);
        entityManager.flush();
        customerUserId = customerUser.getUserId();

        Customer customer = Customer.builder()
                .user(customerUser)
                .nickname("Gildong")
                .phone1("010")
                .phone2("1234")
                .phone3("5678")
                .defaultAddress("Seoul")
                .detailAddress("101")
                .build();
        entityManager.persist(customer);

        User businessUser = User.builder()
                .email("business@test.com")
                .name("Business")
                .passwordHash("hash")
                .build();
        entityManager.persist(businessUser);
        entityManager.flush();
        businessUserId = businessUser.getUserId();

        Business business = Business.builder()
                .user(businessUser)
                .businessNumber("123-45-67890")
                .ownerName("Owner")
                .build();
        entityManager.persist(business);

        Store store = Store.builder()
                .storeName("Tasty Chicken")
                .storeImage("image.png")
                .storeTel1("02")
                .storeTel2("1234")
                .storeTel3("5678")
                .storeDefaultAddress("Seoul")
                .storeDetailAddress("2F")
                .storeRewardAmount(300)
                .storeAnalysisMode(StoreAnalysisMode.LIGHT)
                .business(business)
                .build();
        entityManager.persist(store);
        entityManager.flush();
        storeId = store.getStoreId();

        Order order = Order.builder()
                .store(store)
                .customer(customer)
                .orderAmount(10000)
                .reviewContractAgreed(true)
                .rewardPool(300)
                .likeQuota((short) 3)
                .build();
        order.deliver();
        entityManager.persist(order);
        entityManager.flush();

        Review review = Review.builder()
                .order(order)
                .build();
        review.writeContent("good", (short) 5);
        entityManager.persist(review);
        entityManager.flush();
        reviewId = review.getReviewId();

        Order orderForCreate = Order.builder()
                .store(store)
                .customer(customer)
                .orderAmount(12000)
                .reviewContractAgreed(true)
                .rewardPool(300)
                .likeQuota((short) 3)
                .build();
        orderForCreate.deliver();
        entityManager.persist(orderForCreate);
        entityManager.flush();
        orderIdForCreate = orderForCreate.getOrderId();

        BlockchainTransaction tx = BlockchainTransaction.builder()
                .txHash("0xabc123def4567890abc123def4567890abc123def4567890abc123def4567890")
                .contractAddress("0xbC8E14a0Be53EBD08D7e11101256f2B0e1e7383C")
                .txType(BlockchainTxType.REVIEW_CONTRACT)
                .referenceId(reviewId)
                .build();
        entityManager.persist(tx);
        entityManager.flush();
    }

    private String createToken(Integer userId) {
        return Jwts.builder()
                .claim("userId", userId)
                .setSubject(String.valueOf(userId))
                .signWith(Keys.hmacShaKeyFor(jwtSecret.getBytes(StandardCharsets.UTF_8)), SignatureAlgorithm.HS256)
                .compact();
    }

    private ResponseEntity<String> exchange(String url, HttpMethod method, String token, String body, String... extraHeaders) {
        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_JSON);
        headers.set("Authorization", "Bearer " + token);
        for (int i = 0; i + 1 < extraHeaders.length; i += 2) {
            headers.set(extraHeaders[i], extraHeaders[i + 1]);
        }
        HttpEntity<String> entity = new HttpEntity<>(body, headers);
        String fullUrl = "http://localhost:" + port + url;
        return restTemplate.exchange(fullUrl, method, entity, String.class);
    }

    @TestConfiguration
    static class TestConfig {
        @Bean
        @Primary
        BlockchainService blockchainService() {
            return new BlockchainService(null, null) {
                @Override
                public String recordReviewContract(Review review, Order order, java.time.LocalDateTime expiredAt) {
                    return "0xfeed1234feed1234feed1234feed1234feed1234feed1234feed1234feed1234";
                }

                @Override
                public String getContractAddress() {
                    return "0xbC8E14a0Be53EBD08D7e11101256f2B0e1e7383C";
                }
            };
        }

        @Bean
        @Primary
        RestTemplate restTemplate() {
            return new RestTemplate();
        }

        @Bean
        @Primary
        RedisService redisService() {
            RedisService mock = Mockito.mock(RedisService.class);
            Mockito.when(mock.acquireLock(anyString(), anyString(), any(Duration.class))).thenReturn(true);
            Mockito.doNothing().when(mock).releaseLock(anyString(), anyString());
            Mockito.when(mock.setIfAbsent(anyString(), anyString(), any(Duration.class))).thenReturn(true);
            Mockito.doNothing().when(mock).delete(anyString());
            return mock;
        }

        @Bean
        @Primary
        RedisRepository redisRepository() {
            RedisRepository mock = Mockito.mock(RedisRepository.class);
            Mockito.when(mock.exists(anyString())).thenReturn(false);
            Mockito.when(mock.getTtl(anyString())).thenReturn(-1L);
            return mock;
        }
    }
}
