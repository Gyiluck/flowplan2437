package com.flowplan.ai.service;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.Map;

/**
 * AI分析结果
 * 
 * @author FlowPlan Team
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AiAnalysisResult {
    
    private boolean success;
    private String message;
    private String content;
    private Map<String, Object> metrics;
    private boolean enabled;
    
    public static AiAnalysisResult success(String content, Map<String, Object> metrics) {
        return AiAnalysisResult.builder()
                .success(true)
                .enabled(true)
                .content(content)
                .metrics(metrics)
                .message("分析成功")
                .build();
    }
    
    public static AiAnalysisResult failure(String message) {
        return AiAnalysisResult.builder()
                .success(false)
                .enabled(true)
                .message(message)
                .build();
    }
    
    public static AiAnalysisResult disabled(String message) {
        return AiAnalysisResult.builder()
                .success(false)
                .enabled(false)
                .message(message)
                .build();
    }
}