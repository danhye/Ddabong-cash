package com.ssafy.a108.domain.review.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.util.List;

@Getter
@NoArgsConstructor
public class CreateReviewRequest {

    @NotNull
    private Integer orderId;

    @NotBlank
    private String reviewContent;

    @NotNull
    @Min(1)
    @Max(5)
    private Integer rating;

    @Valid
    @Size(max = 5)
    private List<ImageRequest> images;

    @Getter
    @NoArgsConstructor
    public static class ImageRequest {

        @NotBlank
        private String imageUrl;

        @NotNull
        @Min(1)
        private Integer sortOrder;
    }
}
