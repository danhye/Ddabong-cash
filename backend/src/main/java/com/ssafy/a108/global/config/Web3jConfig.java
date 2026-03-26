package com.ssafy.a108.global.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.scheduling.annotation.EnableAsync;
import org.web3j.crypto.Credentials;
import org.web3j.protocol.Web3j;
import org.web3j.protocol.http.HttpService;

@Configuration
@EnableAsync
public class Web3jConfig {

    @Bean
    public Web3j web3j(@Value("${web3.rpc-url:http://localhost:8545}") String rpcUrl) {
        return Web3j.build(new HttpService(rpcUrl));
    }

    @Bean
    public Credentials credentials(@Value("${web3.private-key:0x0000000000000000000000000000000000000000000000000000000000000000}") String privateKey) {
        return Credentials.create(privateKey);
    }
}
