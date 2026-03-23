package com.ssafy.a108.domain.user.controller;

import com.ssafy.a108.domain.user.dto.CustomerRegisterRequest;
import com.ssafy.a108.domain.user.dto.CustomerRegisterResponse;
import com.ssafy.a108.domain.user.service.CustomerService;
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

    private final CustomerService customerService;

    // 소비자 회원가입
    @PostMapping("/auth/register")
    public ResponseEntity<ApiResponse<CustomerRegisterResponse>> register(
            @Valid @RequestBody CustomerRegisterRequest request) {

        CustomerRegisterResponse response = customerService.register(request);
        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(ApiResponse.success("소비자 회원가입에 성공했습니다.", response));
    }
}