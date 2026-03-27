package com.ssafy.a108.domain.store.controller;

import com.ssafy.a108.domain.store.dto.request.MenuCreateRequest;
import com.ssafy.a108.domain.store.dto.request.MenuStatusUpdateRequest;
import com.ssafy.a108.domain.store.dto.request.MenuUpdateRequest;
import com.ssafy.a108.domain.store.dto.response.MenuResponse;
import com.ssafy.a108.domain.store.service.MenuService;
import com.ssafy.a108.global.common.response.ApiResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.media.Content;
import io.swagger.v3.oas.annotations.media.Schema;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@Tag(name = "메뉴 관리", description = "점주 메뉴 관리 API")
@RestController
@RequestMapping("/api/businesses/me/stores/{storeId}/menus")
@RequiredArgsConstructor
public class MenuController {

    private final MenuService menuService;

    @Operation(summary = "메뉴 등록", description = "점주가 특정 가게에 메뉴를 등록합니다.")
    @ApiResponses(value = {
            @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "201", description = "메뉴 등록 성공",
                    content = @Content(schema = @Schema(implementation = MenuResponse.class))),
            @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "400", description = "유효성 검사 실패"),
            @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "403", description = "해당 가게에 대한 권한 없음"),
            @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "404", description = "존재하지 않는 가게")
    })
    @PostMapping
    public ResponseEntity<ApiResponse<MenuResponse>> createMenu(
            HttpServletRequest request,
            @Parameter(description = "가게 ID", required = true) @PathVariable Integer storeId,
            @Valid @RequestBody MenuCreateRequest menuCreateRequest) {

        Integer userId = (Integer) request.getAttribute("userId");
        MenuResponse response = menuService.createMenu(userId, storeId, menuCreateRequest);
        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(ApiResponse.success("메뉴가 등록되었습니다.", response));
    }

    @Operation(summary = "메뉴 목록 조회", description = "점주가 특정 가게의 전체 메뉴 목록을 조회합니다. STOP 상태 메뉴도 포함합니다.")
    @ApiResponses(value = {
            @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "200", description = "메뉴 목록 조회 성공"),
            @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "400", description = "잘못된 상태값"),
            @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "403", description = "해당 가게에 대한 권한 없음"),
            @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "404", description = "존재하지 않는 가게")
    })
    @GetMapping
    public ResponseEntity<ApiResponse<List<MenuResponse>>> getMenus(
            HttpServletRequest request,
            @Parameter(description = "가게 ID", required = true) @PathVariable Integer storeId,
            @Parameter(description = "메뉴 상태 필터 (SALE, SOLDOUT, STOP). 미입력시 전체 반환")
            @RequestParam(required = false) String status) {

        Integer userId = (Integer) request.getAttribute("userId");
        List<MenuResponse> response = menuService.getMenus(userId, storeId, status);
        return ResponseEntity.ok(ApiResponse.success("메뉴 목록 조회에 성공했습니다.", response));
    }

    @Operation(summary = "메뉴 단건 조회", description = "점주가 특정 메뉴의 상세 정보를 조회합니다.")
    @ApiResponses(value = {
            @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "200", description = "메뉴 조회 성공",
                    content = @Content(schema = @Schema(implementation = MenuResponse.class))),
            @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "403", description = "해당 가게에 대한 권한 없음"),
            @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "404", description = "존재하지 않는 가게 또는 메뉴")
    })
    @GetMapping("/{menuId}")
    public ResponseEntity<ApiResponse<MenuResponse>> getMenu(
            HttpServletRequest request,
            @Parameter(description = "가게 ID", required = true) @PathVariable Integer storeId,
            @Parameter(description = "메뉴 ID", required = true) @PathVariable Integer menuId) {

        Integer userId = (Integer) request.getAttribute("userId");
        MenuResponse response = menuService.getMenu(userId, storeId, menuId);
        return ResponseEntity.ok(ApiResponse.success("메뉴 조회에 성공했습니다.", response));
    }

    @Operation(summary = "메뉴 수정", description = "점주가 메뉴의 이름, 이미지, 가격을 수정합니다.")
    @ApiResponses(value = {
            @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "200", description = "메뉴 수정 성공",
                    content = @Content(schema = @Schema(implementation = MenuResponse.class))),
            @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "400", description = "유효성 검사 실패"),
            @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "403", description = "해당 가게에 대한 권한 없음"),
            @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "404", description = "존재하지 않는 가게 또는 메뉴")
    })
    @PatchMapping("/{menuId}")
    public ResponseEntity<ApiResponse<MenuResponse>> updateMenu(
            HttpServletRequest request,
            @Parameter(description = "가게 ID", required = true) @PathVariable Integer storeId,
            @Parameter(description = "메뉴 ID", required = true) @PathVariable Integer menuId,
            @Valid @RequestBody MenuUpdateRequest menuUpdateRequest) {

        Integer userId = (Integer) request.getAttribute("userId");
        MenuResponse response = menuService.updateMenu(userId, storeId, menuId, menuUpdateRequest);
        return ResponseEntity.ok(ApiResponse.success("메뉴가 수정되었습니다.", response));
    }

    @Operation(summary = "메뉴 상태 변경", description = "점주가 메뉴의 판매 상태를 변경합니다. STOP으로 변경하는 것이 소프트 삭제 역할을 합니다.")
    @ApiResponses(value = {
            @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "200", description = "메뉴 상태 변경 성공",
                    content = @Content(schema = @Schema(implementation = MenuResponse.class))),
            @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "400", description = "유효하지 않은 상태값"),
            @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "403", description = "해당 가게에 대한 권한 없음"),
            @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "404", description = "존재하지 않는 가게 또는 메뉴")
    })
    @PatchMapping("/{menuId}/status")
    public ResponseEntity<ApiResponse<MenuResponse>> updateMenuStatus(
            HttpServletRequest request,
            @Parameter(description = "가게 ID", required = true) @PathVariable Integer storeId,
            @Parameter(description = "메뉴 ID", required = true) @PathVariable Integer menuId,
            @Valid @RequestBody MenuStatusUpdateRequest menuStatusUpdateRequest) {

        Integer userId = (Integer) request.getAttribute("userId");
        MenuResponse response = menuService.updateMenuStatus(userId, storeId, menuId, menuStatusUpdateRequest);
        return ResponseEntity.ok(ApiResponse.success("메뉴 상태가 변경되었습니다.", response));
    }
}
