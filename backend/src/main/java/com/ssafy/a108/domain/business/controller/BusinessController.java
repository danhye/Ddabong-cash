package com.ssafy.a108.domain.business.controller;

import com.ssafy.a108.domain.business.dto.request.BusinessRegisterRequest;
import com.ssafy.a108.domain.business.dto.request.BusinessUpdateRequest;
import com.ssafy.a108.domain.business.dto.response.BusinessLoginResponse;
import com.ssafy.a108.domain.business.dto.response.BusinessProfileResponse;
import com.ssafy.a108.domain.business.dto.response.BusinessRegisterResponse;
import com.ssafy.a108.domain.business.dto.response.BusinessUpdateResponse;
import com.ssafy.a108.domain.business.service.BusinessService;
import com.ssafy.a108.domain.store.dto.response.StoreListResponse;
import com.ssafy.a108.domain.store.service.StoreService;
import com.ssafy.a108.global.common.dto.request.LoginRequest;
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
@RequestMapping("/api/businesses")
@RequiredArgsConstructor
public class BusinessController {

    private final BusinessService businessService;
    private final StoreService storeService;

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

    // 사업자 로그아웃
    @PostMapping("/auth/logout")
    public ResponseEntity<ApiResponse<Void>> logout(
            HttpServletRequest request) {

        String accessToken = extractToken(request);
        if(accessToken == null) {
            throw new BusinessException(ErrorCode.UNAUTHORIZED);
        }

        businessService.logout(accessToken);
        return ResponseEntity
                .ok(ApiResponse.success("로그아웃 되었습니다."));
    }

    // 사업자 정보 조회
    @GetMapping("/me")
    public ResponseEntity<ApiResponse<BusinessProfileResponse>> getProfile(
            HttpServletRequest request) {

        Integer userId = (Integer) request.getAttribute("userId");
        BusinessProfileResponse response = businessService.getProfile(userId);
        return ResponseEntity
                .ok(ApiResponse.success("사업자 정보 조회에 성공했습니다.", response));
    }

    // 내 가게 목록 조회
    @GetMapping("/me/stores")
    public ResponseEntity<ApiResponse<StoreListResponse>> getMyStores(
            HttpServletRequest request) {

        Integer userId = (Integer) request.getAttribute("userId");
        StoreListResponse response = storeService.getMyStores(userId);
        return ResponseEntity
                .ok(ApiResponse.success("내 가게 목록 조회에 성공했습니다.", response));
    }

    // 사업자 정보 수정
    @PatchMapping("/me")
    public ResponseEntity<ApiResponse<BusinessUpdateResponse>> updateProfile(
            HttpServletRequest request,
            @Valid @RequestBody BusinessUpdateRequest updateRequest) {

        Integer userId = (Integer) request.getAttribute("userId");
        BusinessUpdateResponse response = businessService.updateProfile(userId, updateRequest);
        return ResponseEntity
                .ok(ApiResponse.success("사업자 정보가 수정되었습니다.", response));
    }

    // 사업자 회원 탈퇴
    @DeleteMapping("/me")
    public ResponseEntity<ApiResponse<Void>> deactivate(
            HttpServletRequest request) {

        Integer userId = (Integer) request.getAttribute("userId");
        String accessToken = extractToken(request);
        businessService.deactivate(userId, accessToken);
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