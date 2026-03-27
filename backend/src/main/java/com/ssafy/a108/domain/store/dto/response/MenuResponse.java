package com.ssafy.a108.domain.store.dto.response;

import com.ssafy.a108.domain.store.entity.Menu;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Schema(description = "메뉴 응답")
public class MenuResponse {

    @Schema(description = "메뉴 ID", example = "1")
    private final Integer menuId;

    @Schema(description = "메뉴명", example = "불고기 버거")
    private final String menuName;

    @Schema(description = "메뉴 이미지 URL", example = "https://cdn.example.com/images/burger.jpg", nullable = true)
    private final String menuImage;

    @Schema(description = "메뉴 가격 (원 단위)", example = "8900")
    private final Integer price;

    @Schema(description = "판매 상태 (SALE, SOLDOUT, STOP)", example = "SALE")
    private final String menuStatus;

    @Schema(description = "생성시각", example = "2026-03-27T10:00:00")
    private final LocalDateTime createdAt;

    @Schema(description = "수정시각", example = "2026-03-27T10:00:00")
    private final LocalDateTime updatedAt;

    public MenuResponse(Menu menu) {
        this.menuId = menu.getMenuId();
        this.menuName = menu.getMenuName();
        this.menuImage = menu.getMenuImage();
        this.price = menu.getPrice();
        this.menuStatus = menu.getMenuStatus().name();
        this.createdAt = menu.getCreatedAt();
        this.updatedAt = menu.getUpdatedAt();
    }
}
