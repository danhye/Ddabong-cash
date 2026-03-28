package com.ssafy.a108.domain.file.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.UUID;

@Slf4j
@Service
public class FileService {

    private final String uploadDir;

    public FileService(@Value("${file.upload-dir:uploads}") String uploadDir) {
        this.uploadDir = uploadDir;
        createUploadDir();
    }

    private void createUploadDir() {
        try {
            Files.createDirectories(Paths.get(uploadDir, "reviews"));
        } catch (IOException e) {
            log.error("Could not create upload directory", e);
        }
    }

    public String storeFile(MultipartFile file) {
        if (file.isEmpty()) {
            throw new RuntimeException("Failed to store empty file.");
        }

        try {
            String originalFilename = file.getOriginalFilename();
            String extension = "";
            if (originalFilename != null && originalFilename.contains(".")) {
                extension = originalFilename.substring(originalFilename.lastIndexOf("."));
            }
            
            String fileName = UUID.randomUUID().toString() + extension;
            Path targetLocation = Paths.get(uploadDir, "reviews").resolve(fileName);
            Files.copy(file.getInputStream(), targetLocation);

            log.info("File stored successfully: {}", fileName);
            return fileName; 
        } catch (IOException e) {
            log.error("Could not store file", e);
            throw new RuntimeException("Could not store file. Please try again!", e);
        }
    }
}
