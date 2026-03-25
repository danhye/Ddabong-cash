package com.ssafy.a108;

import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import io.jsonwebtoken.SignatureAlgorithm;
import org.junit.jupiter.api.Test;
import java.util.Date;
import java.security.Key;

public class GenerateJwtTest {

    @Test
    public void generateToken() {
        String secret = "localSecretKeyForDevelopmentMinimum256BitsRequired!!";
        // Convert to bytes for HMAC key
        Key key = Keys.hmacShaKeyFor(secret.getBytes());
        
        long tenYears = 1000L * 60 * 60 * 24 * 365 * 10;
        
        String token = Jwts.builder()
                .setSubject("1")
                .claim("role", "CUSTOMER")
                .setIssuedAt(new Date(System.currentTimeMillis()))
                .setExpiration(new Date(System.currentTimeMillis() + tenYears))
                .signWith(key, SignatureAlgorithm.HS384)
                .compact();
                
        System.out.println("\n\n=== NEW TOKEN ===");
        System.out.println(token);
        System.out.println("=================\n\n");
    }
}
