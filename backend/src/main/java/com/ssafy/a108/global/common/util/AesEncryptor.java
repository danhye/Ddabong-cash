package com.ssafy.a108.global.common.util;

import com.ssafy.a108.global.config.AesProperties;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

import javax.crypto.Cipher;
import javax.crypto.spec.IvParameterSpec;
import javax.crypto.spec.SecretKeySpec;
import java.util.Base64;

@Component
@RequiredArgsConstructor
public class AesEncryptor {

    private final AesProperties aesProperties;

    private static final String ALGORITHM = "AES/CBC/PKCS5Padding";

    // IV는 key의 앞 16바이트 사용
    private IvParameterSpec getIv() {
        byte[] ivBytes = aesProperties.getAesSecretKey()
                .substring(0, 16)
                .getBytes();
        return new IvParameterSpec(ivBytes);
    }

    private SecretKeySpec getSecretKey() {
        return new SecretKeySpec(
                aesProperties.getAesSecretKey().getBytes(),
                "AES"
        );
    }

    // 암호화
    public String encrypt(String plainText) {
        try {
            Cipher cipher = Cipher.getInstance(ALGORITHM);
            cipher.init(Cipher.ENCRYPT_MODE, getSecretKey(), getIv());
            byte[] encrypted = cipher.doFinal(plainText.getBytes());
            return Base64.getEncoder().encodeToString(encrypted);
        } catch (Exception e) {
            throw new RuntimeException("암호화 실패", e);
        }
    }

    // 복호화
    public String decrypt(String encryptedText) {
        try {
            Cipher cipher = Cipher.getInstance(ALGORITHM);
            cipher.init(Cipher.DECRYPT_MODE, getSecretKey(), getIv());
            byte[] decoded = Base64.getDecoder().decode(encryptedText);
            return new String(cipher.doFinal(decoded));
        } catch (Exception e) {
            throw new RuntimeException("복호화 실패", e);
        }
    }

    // 마스킹 처리 (응답 시 사용)
    public String maskAccountNumber(String accountNumber) {
        if (accountNumber == null || accountNumber.length() < 4) {
            return "****";
        }
        return "****" + accountNumber.substring(accountNumber.length() - 4);
    }

    public String maskName(String name) {
        if (name == null || name.isEmpty()) return "*";
        if (name.length() == 1) return "*";
        return name.charAt(0) + "*".repeat(name.length() - 1);
    }
}