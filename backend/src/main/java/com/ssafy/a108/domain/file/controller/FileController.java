package com.ssafy.a108.domain.file.controller;

import com.ssafy.a108.domain.file.service.FileService;
import com.ssafy.a108.global.common.response.ApiResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/files")
@RequiredArgsConstructor
public class FileController {

    private final FileService fileService;

    @PostMapping("/upload")
    public ResponseEntity<ApiResponse<Map<String, String>>> uploadFile(
            @RequestParam("file") MultipartFile file
    ) {
        String fileName = fileService.storeFile(file);
        
        // Construct the accessible URL
        // In a real environment, this might be a CDN or S3 URL.
        // For local development, we'll serve it from our server.
        // 변경
String fileUrl = "https://j14a108.p.ssafy.io/uploads/reviews/" + fileName;

        Map<String, String> response = new HashMap<>();
        response.put("fileName", fileName);
        response.put("fileUrl", fileUrl);

        return ResponseEntity.ok(ApiResponse.success("파일 업로드 성공", response));
    }
}
