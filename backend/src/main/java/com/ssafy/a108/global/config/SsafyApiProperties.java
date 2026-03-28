package com.ssafy.a108.global.config;

import lombok.Getter;
import lombok.Setter;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

@Getter
@Setter
@Component
@ConfigurationProperties(prefix = "ssafy.api")
public class SsafyApiProperties {

    private String baseUrl;
    private String apiKey;
    private String managerId;
    private String institutionCode;
    private String fintechAppNo;
    private String platformAccountNo;
    private String platformUserKey;
    private String accountTypeUniqueNo;
    private String authText;
    private String platformWallet;
    private Integer platformWalletId;
    private String platformWalletPrivateKey;
}