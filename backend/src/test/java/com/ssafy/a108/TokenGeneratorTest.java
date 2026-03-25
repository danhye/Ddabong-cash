package com.ssafy.a108;

import com.ssafy.a108.global.auth.JwtProvider;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

@SpringBootTest(classes = YourProjectApplication.class)
public class TokenGeneratorTest {

    @Autowired
    private JwtProvider jwtProvider;

    @Test
    public void generateToken() {
        // userId 1, role "CUSTOMER" (또는 "USER")
        String token = jwtProvider.generateAccessToken(1, "CUSTOMER");
        System.out.println("===================================================");
        System.out.println("BEARER_TOKEN_FOR_TESTING: " + token);
        System.out.println("===================================================");
    }
}
