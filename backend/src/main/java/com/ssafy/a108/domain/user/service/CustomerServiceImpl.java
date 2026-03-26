package com.ssafy.a108.domain.user.service;

import at.favre.lib.crypto.bcrypt.BCrypt;
import com.ssafy.a108.domain.user.dto.request.CustomerRegisterRequest;
import com.ssafy.a108.domain.user.dto.request.CustomerUpdateRequest;
import com.ssafy.a108.domain.user.dto.response.CustomerProfileResponse;
import com.ssafy.a108.domain.user.dto.response.CustomerUpdateResponse;
import com.ssafy.a108.domain.user.entity.User;
import com.ssafy.a108.global.common.dto.request.LoginRequest;
import com.ssafy.a108.domain.user.dto.response.CustomerLoginResponse;
import com.ssafy.a108.domain.user.dto.response.CustomerRegisterResponse;
import com.ssafy.a108.domain.user.entity.Customer;
import com.ssafy.a108.domain.user.entity.UserStatus;
import com.ssafy.a108.domain.user.repository.CustomerRepository;
import com.ssafy.a108.domain.user.repository.UserRepository;
import com.ssafy.a108.domain.wallet.entity.Wallet;
import com.ssafy.a108.domain.wallet.entity.WalletType;
import com.ssafy.a108.domain.wallet.repository.WalletRepository;
import com.ssafy.a108.global.auth.JwtProperties;
import com.ssafy.a108.global.auth.JwtProvider;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import com.ssafy.a108.infra.redis.RedisRepository;
import lombok.RequiredArgsConstructor;
import org.web3j.crypto.ECKeyPair;
import org.web3j.crypto.Keys;
import org.springframework.data.domain.Page;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class CustomerServiceImpl implements CustomerService{

    private final UserRepository userRepository;
    private final CustomerRepository customerRepository;
    private final WalletRepository walletRepository;
    private final JwtProvider jwtProvider;
    private final RedisRepository redisRepository;
    private final JwtProperties jwtProperties;

    private static final String ROLE_CUSTOMER = "CUSTOMER";

    /* ?뚮퉬???뚯썝媛??*/
    @Transactional
    public CustomerRegisterResponse register(CustomerRegisterRequest request) {

        // 1. ?대찓??以묐났 ?뺤씤
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new BusinessException(ErrorCode.DUPLICATE_EMAIL);
        }

        // 2. 鍮꾨?踰덊샇 BCrypt ?뷀샇??
        String passwordHash = BCrypt.withDefaults()
                .hashToString(12, request.getPassword().toCharArray());

        // 3. User ???
        User user = User.builder()
                .email(request.getEmail())
                .name(request.getName())
                .passwordHash(passwordHash)
                .build();
        userRepository.save(user);

        // 4. Customer ???
        Customer customer = Customer.builder()
                .user(user)
                .nickname(request.getNickname())
                .phone1(request.getPhone1())
                .phone2(request.getPhone2())
                .phone3(request.getPhone3())
                .defaultAddress(request.getDefaultAddress())
                .detailAddress(request.getDetailAddress())
                .build();
        customerRepository.save(customer);

        // 5. Wallet ?앹꽦 (?꾩떆 二쇱냼 - 異뷀썑 釉붾줉泥댁씤 ?곕룞 ??援먯껜)
        Wallet wallet = Wallet.builder()
                .walletType(WalletType.CUSTOMER)
                .walletAddress(generateWalletAddress())
                .user(user)
                .build();
        walletRepository.save(wallet);

        return new CustomerRegisterResponse(user, customer, wallet);
    }

    /* ?뚮퉬??濡쒓렇??*/
    @Transactional
    public CustomerLoginResponse login(LoginRequest request) {

        // 1. ?대찓?쇰줈 ?ъ슜??議고쉶
        User user = userRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new BusinessException(ErrorCode.INVALID_CREDENTIALS));

        // 2. ?덊눜 怨꾩젙 ?뺤씤
        if(user.getUserStatus() == UserStatus.INACTIVE) {
            throw new BusinessException(ErrorCode.INACTIVE_ACCOUNT);
        }

        // 3. 鍮꾨?踰덊샇 寃利?
        BCrypt.Result result = BCrypt.verifyer()
                .verify(request.getPassword().toCharArray(),
                        user.getPasswordHash());
        if(!result.verified) {
            throw new BusinessException(ErrorCode.INVALID_CREDENTIALS);
        }

        // 4. 留덉?留?濡쒓렇???쒓컙 ?낅뜲?댄듃
        user.updateLastLoginAt();

        // 5. JWT 諛쒓툒
        String accessToken = jwtProvider.generateAccessToken(
                user.getUserId(), ROLE_CUSTOMER);
        String refreshToken = jwtProvider.generateRefreshToken(
                user.getUserId()
        );

        // 6. Refresh Token Redis ???
        long refreshTtlSeconds = jwtProperties.getRefreshTokenExpiration() / 1000;
        redisRepository.save(
            "refresh:" + user.getUserId(),
                refreshToken,
                refreshTtlSeconds
        );

        // role Redis ???
        redisRepository.save(
                "role:" + user.getUserId(),
                ROLE_CUSTOMER,
                refreshTtlSeconds
        );

        // 7. Customer ?됰꽕??議고쉶
        Customer customer = customerRepository
                .findById(user.getUserId())
                .orElseThrow(() -> new BusinessException(ErrorCode.USER_NOT_FOUND));

        return CustomerLoginResponse.builder()
                .accessToken(accessToken)
                .refreshToken(refreshToken)
                .customerId(user.getUserId())
                .nickname(customer.getNickname())
                .build();
    }

    /* ?뚮퉬??濡쒓렇?꾩썐 */
    @Transactional
    public void logout(String accessToken) {

        // 1. AccessToken?먯꽌 userId 異붿텧
        Integer userId = jwtProvider.getUserId(accessToken);

        // 2. AccessToken 釉붾옓由ъ뒪???깅줉 (?⑥? 留뚮즺?쒓컙 ?숈븞 ?좎?)
        long accessTtlSeconds = jwtProperties.getAccessTokenExpiration() / 1000;
        redisRepository.save(
                "blacklist:" + accessToken,
                "logout",
                accessTtlSeconds
        );

        // 3. RefreshToken ??젣
        redisRepository.delete("refresh:" + userId);

        // 4. Role ??젣
        redisRepository.delete("role:" + userId);
    }

    /* ?뚮퉬???뺣낫 議고쉶 */
    @Transactional(readOnly = true)
    public CustomerProfileResponse getProfile(Integer userId) {

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.USER_NOT_FOUND));

        Customer customer = customerRepository.findById(userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.USER_NOT_FOUND));

        return new CustomerProfileResponse(user, customer);
    }

    /* ?뚮퉬???뺣낫 ?섏젙 */
    @Transactional
    public CustomerUpdateResponse updateProfile(Integer userId, CustomerUpdateRequest request) {

        // 紐⑤뱺 ?꾨뱶媛 鍮꾩뼱?덉쑝硫?400 ?ㅻ쪟
        if(request.isEmpty()) {
            throw new BusinessException(ErrorCode.INVALID_REQUEST);
        }

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.USER_NOT_FOUND));

        Customer customer = customerRepository.findById(userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.USER_NOT_FOUND));

        customer.updateProfile(
                request.getNickname(),
                request.getPhone1(),
                request.getPhone2(),
                request.getPhone3(),
                request.getDefaultAddress(),
                request.getDetailAddress()
        );

        return new CustomerUpdateResponse(user, customer);
    }

    /* ?뚮퉬???뚯썝 ?덊눜 */
    @Transactional
    public void deactivate(Integer userId, String accessToken) {

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.USER_NOT_FOUND));

        if(user.getUserStatus() == UserStatus.INACTIVE) {
            throw new BusinessException(ErrorCode.ALREADY_INACTIVE);
        }

        // ?뚰봽???쒕━??
        user.deactivate();

        // AccessToken 釉붾옓由ъ뒪???깅줉
        long accessTtlSeconds = jwtProperties.getAccessTokenExpiration() / 1000;
        redisRepository.save(
                "blacklist:" + accessToken,
                "deactivate",
                accessTtlSeconds
        );

        // RefreshToken / Role ??젣
        redisRepository.delete("refresh:" + userId);
        redisRepository.delete("role:" + userId);
    }


    private String generateWalletAddress() {
        try {
            ECKeyPair keyPair = Keys.createEcKeyPair();
            return "0x" + Keys.getAddress(keyPair);
        } catch (Exception e) {
            throw new BusinessException(ErrorCode.INVALID_REQUEST);
        }
    }

}

