package com.ssafy.a108.infra.ai.config;

import lombok.Getter;
import lombok.Setter;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.web.client.RestClient;

@Configuration
@EnableConfigurationProperties(AiClientConfig.AiProperties.class)
public class AiClientConfig {

    @Bean
    public RestClient aiRestClient(AiProperties properties) {
        // 환경별 AI 서버 주소와 타임아웃을 공통 설정으로 묶는다.
        SimpleClientHttpRequestFactory requestFactory = new SimpleClientHttpRequestFactory();
        requestFactory.setConnectTimeout(properties.getConnectTimeoutMs());
        requestFactory.setReadTimeout(properties.getReadTimeoutMs());

        return RestClient.builder()
                .baseUrl(properties.getBaseUrl())
                .requestFactory(requestFactory)
                .build();
    }

    @Getter
    @Setter
    @ConfigurationProperties(prefix = "ai")
    public static class AiProperties {
        private String baseUrl;
        private int connectTimeoutMs = 5000;
        private int readTimeoutMs = 30000;
    }
}
