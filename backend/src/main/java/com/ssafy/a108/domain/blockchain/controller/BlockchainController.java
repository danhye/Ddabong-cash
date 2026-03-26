package com.ssafy.a108.domain.blockchain.controller;

import com.ssafy.a108.domain.blockchain.dto.ReviewContractDetailResponse;
import com.ssafy.a108.domain.blockchain.dto.ReviewContractListResponse;
import com.ssafy.a108.domain.blockchain.dto.ReviewContractOnchainResponse;
import com.ssafy.a108.domain.blockchain.dto.ReviewContractResponse;
import com.ssafy.a108.domain.blockchain.dto.StoreReviewContractListResponse;
import com.ssafy.a108.domain.blockchain.dto.SubmitContractRequest;
import com.ssafy.a108.domain.blockchain.service.ContractService;
import com.ssafy.a108.global.auth.SecurityUtils;
import com.ssafy.a108.global.common.response.ApiResponse;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/contracts")
public class BlockchainController {

    private final ContractService contractService;

    public BlockchainController(ContractService contractService) {
        this.contractService = contractService;
    }

    @PostMapping
    public ResponseEntity<ApiResponse<ReviewContractResponse>> submitReviewContract(
            @RequestHeader("Idempotency-Key") String idempotencyKey,
            @Valid @RequestBody SubmitContractRequest request
    ) {
        Integer customerId = SecurityUtils.getCurrentUserId();
        ReviewContractResponse response = contractService.submitReviewContract(
                customerId, request.getOrderId(), idempotencyKey
        );
        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(ApiResponse.success("리뷰계약이 생성되었습니다.", response));
    }

    @GetMapping("/{contractId}")
    public ResponseEntity<ApiResponse<ReviewContractDetailResponse>> getReviewContractDetail(
            @PathVariable Integer contractId
    ) {
        Integer userId = SecurityUtils.getCurrentUserId();
        ReviewContractDetailResponse response = contractService.getReviewContractDetail(userId, contractId);
        return ResponseEntity
                .status(HttpStatus.OK)
                .body(ApiResponse.success("리뷰계약 조회에 성공했습니다.", response));
    }

    @GetMapping
    public ResponseEntity<ApiResponse<ReviewContractListResponse>> getReviewContracts(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size
    ) {
        Integer customerId = SecurityUtils.getCurrentUserId();
        ReviewContractListResponse response = contractService.getReviewContractsForCustomer(customerId, page, size);
        return ResponseEntity
                .status(HttpStatus.OK)
                .body(ApiResponse.success("리뷰계약 목록 조회에 성공했습니다.", response));
    }

    @GetMapping("/stores/{storeId}")
    public ResponseEntity<ApiResponse<StoreReviewContractListResponse>> getReviewContractsForStore(
            @PathVariable Integer storeId,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size
    ) {
        Integer businessId = SecurityUtils.getCurrentUserId();
        StoreReviewContractListResponse response =
                contractService.getReviewContractsForStore(businessId, storeId, page, size);
        return ResponseEntity
                .status(HttpStatus.OK)
                .body(ApiResponse.success("가게 리뷰계약 목록 조회에 성공했습니다.", response));
    }

    @GetMapping("/{contractId}/onchain")
    public ResponseEntity<ApiResponse<ReviewContractOnchainResponse>> getOnchainInfo(
            @PathVariable Integer contractId
    ) {
        Integer userId = SecurityUtils.getCurrentUserId();
        ReviewContractOnchainResponse response =
                contractService.getReviewContractOnchainInfo(userId, contractId);
        return ResponseEntity
                .status(HttpStatus.OK)
                .body(ApiResponse.success("온체인 정보 조회에 성공했습니다.", response));
    }
}
