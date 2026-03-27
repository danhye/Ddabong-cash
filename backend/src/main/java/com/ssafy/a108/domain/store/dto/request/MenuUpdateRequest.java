package com.ssafy.a108.domain.store.dto.request;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Getter
@NoArgsConstructor
@Schema(description = "메뉴 수정 요청")
public class MenuUpdateRequest {

    @NotBlank(message = "메뉴명은 필수입니다.")
    @Size(max = 100, message = "메뉴명은 100자 이하여야 합니다.")
    @Schema(description = "메뉴명", example = "불고기 버거 (신)", requiredMode = Schema.RequiredMode.REQUIRED)
    private String menuName;

    @Size(max = 500, message = "이미지 URL은 500자 이하여야 합니다.")
    @Schema(description = "메뉴 이미지 URL. null 전송 시 이미지 제거", example = "https://cdn.example.com/images/burger_new.jpg", nullable = true)
    private String menuImage;

    @NotNull(message = "가격은 필수입니다.")
    @Positive(message = "가격은 0보다 커야 합니다.")
    @Schema(description = "메뉴 가격 (원 단위)", example = "9500", requiredMode = Schema.RequiredMode.REQUIRED)
    private Integer price;
}
