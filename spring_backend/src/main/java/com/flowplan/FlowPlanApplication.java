package com.flowplan;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.openfeign.EnableFeignClients;
import org.springframework.data.jpa.repository.config.EnableJpaAuditing;

/**
 * FlowPlan应用程序启动类
 */
@SpringBootApplication
@EnableFeignClients
@EnableJpaAuditing
public class FlowPlanApplication {
    
    public static void main(String[] args) {
        SpringApplication.run(FlowPlanApplication.class, args);
    }
}