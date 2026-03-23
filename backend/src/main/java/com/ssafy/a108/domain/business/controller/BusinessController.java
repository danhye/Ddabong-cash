package com.ssafy.a108.domain.business.controller;

import com.ssafy.a108.domain.business.dto.request.BusinessRegisterRequest;
import com.ssafy.a108.domain.business.dto.response.BusinessLoginResponse;
import com.ssafy.a108.domain.business.dto.response.BusinessRegisterResponse;
import com.ssafy.a108.domain.business.service.BusinessService;
import com.ssafy.a108.global.common.dto.request.LoginRequest;
import com.ssafy.a108.global.common.response.ApiResponse;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/businesses")
@RequiredArgsConstructor
public class BusinessController {

    private final BusinessService businessService;

    // 사업자 회원가입
    @PostMapping("/auth/signup")
    public ResponseEntity<ApiResponse<BusinessRegisterResponse>> register(
            @Valid @RequestBody BusinessRegisterRequest request) {

        BusinessRegisterResponse response = businessService.register(request);
        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(ApiResponse.success("사업자 회원가입에 성공했습니다.", response));
    }

    // 사업자 로그인
    @PostMapping("/auth/login")
    public ResponseEntity<ApiResponse<BusinessLoginResponse>> login(
            @Valid @RequestBody LoginRequest request) {

        BusinessLoginResponse response = businessService.login(request);
        return ResponseEntity
                .ok(ApiResponse.success("로그인에 성공했습니다.", response));

    }
}