package com.ssafy.a108.domain.report.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
@Schema(description = "긍정 태그 응답")
public class PositiveTagResponse {

    @Schema(description = "태그명")
    private String name;

    @Schema(description = "등장 횟수")
    private Integer freq;
}
