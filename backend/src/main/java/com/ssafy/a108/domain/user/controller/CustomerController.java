package com.ssafy.a108.domain.user.controller;

import com.ssafy.a108.domain.user.dto.request.CustomerRegisterRequest;
import com.ssafy.a108.global.common.dto.request.LoginRequest;
import com.ssafy.a108.domain.user.dto.response.CustomerLoginResponse;
import com.ssafy.a108.domain.user.dto.response.CustomerRegisterResponse;
import com.ssafy.a108.domain.user.service.CustomerService;
import com.ssafy.a108.domain.user.service.CustomerServiceImpl;
import com.ssafy.a108.global.common.response.ApiResponse;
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
}