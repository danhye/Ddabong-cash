package com.ssafy.a108.domain.business.service;

import at.favre.lib.crypto.bcrypt.BCrypt;
import com.ssafy.a108.domain.business.dto.request.BusinessRegisterRequest;
import com.ssafy.a108.domain.business.dto.response.BusinessRegisterResponse;
import com.ssafy.a108.domain.business.entity.Business;
import com.ssafy.a108.domain.business.repository.BusinessRepository;
import com.ssafy.a108.domain.user.entity.Users;
import com.ssafy.a108.domain.user.repository.UsersRepository;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class BusinessService {

    private final UsersRepository usersRepository;
    private final BusinessRepository businessRepository;

    // 사업자 회원가입
    @Transactional
    public BusinessRegisterResponse register(BusinessRegisterRequest request) {

        // 1. 이메일 중복 확인
        if (usersRepository.existsByEmail(request.getEmail())) {
            throw new BusinessException(ErrorCode.DUPLICATE_EMAIL);
        }

        // 2. 사업자등록번호 중복 확인
        if (businessRepository.existsByBusinessNumber(request.getBusinessNumber())) {
            throw new BusinessException(ErrorCode.DUPLICATE_BUSINESS_NUMBER);
        }

        // 3. 비밀번호 BCrypt 암호화
        String passwordHash = BCrypt.withDefaults()
                .hashToString(12, request.getPassword().toCharArray());

        // 4. Users 저장
        Users users = Users.builder()
                .email(request.getEmail())
                .name(request.getName())
                .passwordHash(passwordHash)
                .build();
        usersRepository.save(users);

        // 5. Business 저장
        Business business = Business.builder()
                .users(users)
                .businessNumber(request.getBusinessNumber())
                .ownerName(request.getOwnerName())
                .build();
        businessRepository.save(business);

        return new BusinessRegisterResponse(users, business);
    }
}