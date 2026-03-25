package com.ssafy.a108.domain.user.controller;

import com.ssafy.a108.domain.user.dto.request.CustomerRegisterRequest;
import com.ssafy.a108.domain.user.dto.request.CustomerUpdateRequest;
import com.ssafy.a108.domain.user.dto.response.CustomerProfileResponse;
import com.ssafy.a108.domain.user.dto.response.CustomerUpdateResponse;
import com.ssafy.a108.global.common.dto.request.LoginRequest;
import com.ssafy.a108.domain.user.dto.response.CustomerLoginResponse;
import com.ssafy.a108.domain.user.dto.response.CustomerRegisterResponse;
import com.ssafy.a108.domain.user.service.CustomerService;
import com.ssafy.a108.domain.user.service.CustomerServiceImpl;
import com.ssafy.a108.global.common.response.ApiResponse;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/customers")
@RequiredArgsConstructor
public class CustomerController {

    private final CustomerServiceImpl customerServiceImpl;
    private final CustomerService customerService;

    // 소비자 회원가입
    @PostMapping("/auth/signup")
    public ResponseEntity<ApiResponse<CustomerRegisterResponse>> register(
            @Valid @RequestBody CustomerRegisterRequest request) {

        CustomerRegisterResponse response = customerServiceImpl.register(request);
        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(ApiResponse.success("소비자 회원가입에 성공했습니다.", response));
    }

    // 소비자 로그인
    @PostMapping("/auth/login")
    public ResponseEntity<ApiResponse<CustomerLoginResponse>> login(
            @Valid @RequestBody LoginRequest request) {
        CustomerLoginResponse response = customerService.login(request);
        return ResponseEntity.ok(ApiResponse.success("로그인에 성공했습니다.", response));
    }

    // 소비자 로그아웃
    @PostMapping("/auth/logout")
    public ResponseEntity<ApiResponse<Void>> logout(
            HttpServletRequest request) {

        String accessToken = extractToken(request);
        if(accessToken == null) {
            throw new BusinessException(ErrorCode.UNAUTHORIZED);
        }

        customerService.logout(accessToken);
        return ResponseEntity
                .ok(ApiResponse.success("로그아웃 되었습니다."));
    }

    // 소비자 정보 조회
    @GetMapping("/me")
    public ResponseEntity<ApiResponse<CustomerProfileResponse>> getProfile(
            HttpServletRequest request) {

        Integer userId = (Integer) request.getAttribute("userId");
        CustomerProfileResponse response = customerService.getProfile(userId);
        return ResponseEntity
                .ok(ApiResponse.success("소비자 정보 조회에 성공했습니다.", response));
    }

    // 소비자 정보 수정
    @PatchMapping("/me")
    public ResponseEntity<ApiResponse<CustomerUpdateResponse>> updateProfile(
            HttpServletRequest request,
            @Valid @RequestBody CustomerUpdateRequest updateRequest) {

        Integer userId = (Integer) request.getAttribute("userId");
        CustomerUpdateResponse response = customerService.updateProfile(userId, updateRequest);
        return ResponseEntity
                .ok(ApiResponse.success("소비자 정보가 수정되었습니다.", response));
    }

    // 소비자 회원 탈퇴
    @DeleteMapping("/me")
    public ResponseEntity<ApiResponse<Void>> deactivate(
            HttpServletRequest request) {

        Integer userId = (Integer) request.getAttribute("userId");
        String accessToken = extractToken(request);
        customerService.deactivate(userId, accessToken);
        return ResponseEntity
                .ok(ApiResponse.success("회원 탈퇴가 완료되었습니다."));
    }


    // Authorization 헤더에서 토큰 추출
    private String extractToken(HttpServletRequest request) {
        String header = request.getHeader("Authorization");
        if(header != null && header.startsWith("Bearer ")) {
            return header.substring(7);
        }
        return null;
    }

}