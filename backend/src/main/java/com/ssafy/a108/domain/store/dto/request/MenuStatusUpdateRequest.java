package com.ssafy.a108.domain.store.dto.request;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotBlank;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Getter
@NoArgsConstructor
@Schema(description = "메뉴 상태 변경 요청")
public class MenuStatusUpdateRequest {

    @NotBlank(message = "메뉴 상태는 필수입니다.")
    @Schema(description = "변경할 메뉴 상태 (SALE, SOLDOUT, STOP)", example = "STOP", requiredMode = Schema.RequiredMode.REQUIRED)
    private String menuStatus;
}
