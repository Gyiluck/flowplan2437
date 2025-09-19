package com.flowplan.excel.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

/**
 * Excel上传请求DTO
 * 
 * @author FlowPlan Team
 */
@Data
public class ExcelUploadRequest {
    
    /**
     * 关联项目ID
     */
    @NotNull(message = "项目ID不能为空")
    private Long projectId;
    
    /**
     * 需求提供方
     */
    private String demander;
    
    /**
     * 文件描述
     */
    private String description;
}