package com.example.salespaymentservice;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.openfeign.EnableFeignClients;

@SpringBootApplication
@EnableFeignClients
public class SalesPaymentServiceApplication {

    public static void main(String[] args) {
        SpringApplication.run(SalesPaymentServiceApplication.class, args);
    }
}
