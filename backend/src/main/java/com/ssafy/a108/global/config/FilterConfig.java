package com.ssafy.a108.global.config;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.ssafy.a108.global.auth.JwtFilter;
import com.ssafy.a108.global.auth.JwtProvider;
import com.ssafy.a108.infra.redis.RedisRepository;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.boot.web.servlet.FilterRegistrationBean;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class FilterConfig {

    @Bean
    @ConditionalOnProperty(
            name = "auth.jwt-filter-enabled",
            havingValue = "true",
            matchIfMissing = true
    )
    public FilterRegistrationBean<JwtFilter> jwtFilter(
            JwtProvider jwtProvider,
            RedisRepository redisRepository,
            ObjectMapper objectMapper) {

        FilterRegistrationBean<JwtFilter> registrationBean =
                new FilterRegistrationBean<>();

        registrationBean.setFilter(
                new JwtFilter(jwtProvider, redisRepository, objectMapper)
        );
        registrationBean.addUrlPatterns("/api/*");
        registrationBean.setOrder(1);

        return registrationBean;
    }
}
