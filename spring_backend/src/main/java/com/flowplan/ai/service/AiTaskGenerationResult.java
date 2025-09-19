package com.flowplan.ai.service;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.Map;

/**
 * AI任务生成结果
 * 
 * @author FlowPlan Team
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AiTaskGenerationResult {
    
    private boolean success;
    private String message;
    private String content;
    private Map<String, Object> suggestions;
    private boolean enabled;
    
    public static AiTaskGenerationResult success(String content, Map<String, Object> suggestions) {
        return AiTaskGenerationResult.builder()
                .success(true)
                .enabled(true)
                .content(content)
                .suggestions(suggestions)
                .message("任务生成成功")
                .build();
    }
    
    public static AiTaskGenerationResult failure(String message) {
        return AiTaskGenerationResult.builder()
                .success(false)
                .enabled(true)
                .message(message)
                .build();
    }
    
    public static AiTaskGenerationResult disabled(String message) {
        return AiTaskGenerationResult.builder()
                .success(false)
                .enabled(false)
                .message(message)
                .build();
    }
}