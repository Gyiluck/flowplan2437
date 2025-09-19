package com.flowplan.excel.controller;

import com.flowplan.auth.util.JwtTokenUtil;
import com.flowplan.common.dto.ApiResponse;
import com.flowplan.excel.dto.ExcelParseResult;
import com.flowplan.excel.dto.ExcelPlanResponse;
import com.flowplan.excel.dto.ExcelUploadRequest;
import com.flowplan.excel.service.ExcelService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.validation.Valid;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.domain.Page;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;

/**
 * Excel处理控制器
 * 
 * @author FlowPlan Team
 */
@Slf4j
@RestController
@RequestMapping("/excel")
@Tag(name = "Excel管理", description = "Excel文件处理相关接口")
public class ExcelController {
    
    @Autowired
    private ExcelService excelService;
    
    @Autowired
    private JwtTokenUtil jwtTokenUtil;
    
    @Value("${jwt.header}")
    private String tokenHeader;
    
    @Value("${jwt.prefix}")
    private String tokenPrefix;
    
    /**
     * 上传Excel文件
     */
    @PostMapping("/upload")
    @Operation(summary = "上传Excel文件", description = "上传Excel需求文件到指定项目")
    @PreAuthorize("hasRole('ADMIN') or hasRole('DEVELOPER') or hasRole('DEMANDER')")
    public ResponseEntity<ApiResponse<ExcelPlanResponse>> uploadExcel(
            @Parameter(description = "Excel文件") @RequestParam("file") MultipartFile file,
            @Parameter(description = "项目ID") @RequestParam("projectId") Long projectId,
            @Parameter(description = "需求提供方") @RequestParam(value = "demander", required = false) String demander,
            @Parameter(description = "描述") @RequestParam(value = "description", required = false) String description,
            HttpServletRequest httpRequest) {
        try {
            Long userId = getUserIdFromToken(httpRequest);
            
            ExcelUploadRequest request = new ExcelUploadRequest();
            request.setProjectId(projectId);
            request.setDemander(demander);
            request.setDescription(description);
            
            ExcelPlanResponse response = excelService.uploadExcel(file, request, userId);
            return ResponseEntity.ok(ApiResponse.success("Excel文件上传成功", response));
        } catch (Exception e) {
            log.error("上传Excel文件失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "上传Excel文件失败: " + e.getMessage()));
        }
    }
    
    /**
     * 解析Excel文件
     */
    @PostMapping("/parse")
    @Operation(summary = "解析Excel文件", description = "解析已上传的Excel文件内容")
    public ResponseEntity<ApiResponse<ExcelParseResult>> parseExcel(
            @Parameter(description = "Excel计划ID") @RequestParam("excelPlanId") Long excelPlanId) {
        try {
            ExcelPlanResponse excelPlan = excelService.getExcelPlan(excelPlanId);
            ExcelParseResult parseResult = excelService.parseExcelFile(excelPlan.getFilePath());
            return ResponseEntity.ok(ApiResponse.success("Excel文件解析成功", parseResult));
        } catch (Exception e) {
            log.error("解析Excel文件失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "解析Excel文件失败: " + e.getMessage()));
        }
    }
    
    /**
     * 获取Excel计划详情
     */
    @GetMapping("/{excelPlanId}")
    @Operation(summary = "获取Excel计划详情", description = "根据ID获取Excel计划的详细信息")
    public ResponseEntity<ApiResponse<ExcelPlanResponse>> getExcelPlan(@PathVariable Long excelPlanId) {
        try {
            ExcelPlanResponse response = excelService.getExcelPlan(excelPlanId);
            return ResponseEntity.ok(ApiResponse.success("获取Excel计划详情成功", response));
        } catch (Exception e) {
            log.error("获取Excel计划详情失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "获取Excel计划详情失败: " + e.getMessage()));
        }
    }
    
    /**
     * 分页查询Excel计划列表
     */
    @GetMapping
    @Operation(summary = "分页查询Excel计划", description = "根据条件分页查询Excel计划列表")
    public ResponseEntity<ApiResponse<Page<ExcelPlanResponse>>> getExcelPlans(
            @Parameter(description = "项目ID") @RequestParam(required = false) Long projectId,
            @Parameter(description = "上传用户ID") @RequestParam(required = false) Long uploadUserId,
            @Parameter(description = "关键词搜索") @RequestParam(required = false) String keyword,
            @Parameter(description = "页码，从0开始") @RequestParam(defaultValue = "0") int page,
            @Parameter(description = "每页大小") @RequestParam(defaultValue = "10") int size) {
        try {
            Page<ExcelPlanResponse> response = excelService.getExcelPlans(projectId, uploadUserId, keyword, page, size);
            return ResponseEntity.ok(ApiResponse.success("查询Excel计划列表成功", response));
        } catch (Exception e) {
            log.error("查询Excel计划列表失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "查询Excel计划列表失败: " + e.getMessage()));
        }
    }
    
    /**
     * 获取项目下的Excel计划列表
     */
    @GetMapping("/project/{projectId}")
    @Operation(summary = "获取项目Excel计划", description = "获取指定项目下的所有Excel计划")
    public ResponseEntity<ApiResponse<List<ExcelPlanResponse>>> getProjectExcelPlans(@PathVariable Long projectId) {
        try {
            List<ExcelPlanResponse> response = excelService.getProjectExcelPlans(projectId);
            return ResponseEntity.ok(ApiResponse.success("获取项目Excel计划成功", response));
        } catch (Exception e) {
            log.error("获取项目Excel计划失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "获取项目Excel计划失败: " + e.getMessage()));
        }
    }
    
    /**
     * 删除Excel计划
     */
    @DeleteMapping("/{excelPlanId}")
    @Operation(summary = "删除Excel计划", description = "删除指定的Excel计划及文件")
    @PreAuthorize("hasRole('ADMIN') or hasRole('DEVELOPER') or hasRole('DEMANDER')")
    public ResponseEntity<ApiResponse<Void>> deleteExcelPlan(
            @PathVariable Long excelPlanId,
            HttpServletRequest httpRequest) {
        try {
            Long userId = getUserIdFromToken(httpRequest);
            excelService.deleteExcelPlan(excelPlanId, userId);
            return ResponseEntity.ok(ApiResponse.success("Excel计划删除成功"));
        } catch (Exception e) {
            log.error("删除Excel计划失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "删除Excel计划失败: " + e.getMessage()));
        }
    }
    
    /**
     * 下载Excel文件
     */
    @GetMapping("/{excelPlanId}/download")
    @Operation(summary = "下载Excel文件", description = "下载指定的Excel文件")
    public ResponseEntity<byte[]> downloadExcel(
            @PathVariable Long excelPlanId,
            HttpServletResponse response) {
        try {
            ExcelPlanResponse excelPlan = excelService.getExcelPlan(excelPlanId);
            byte[] fileContent = excelService.downloadExcel(excelPlanId);
            
            String encodedFileName = URLEncoder.encode(excelPlan.getFileName(), StandardCharsets.UTF_8);
            
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_OCTET_STREAM);
            headers.setContentDispositionFormData("attachment", encodedFileName);
            headers.setContentLength(fileContent.length);
            
            return ResponseEntity.ok()
                    .headers(headers)
                    .body(fileContent);
                    
        } catch (Exception e) {
            log.error("下载Excel文件失败: {}", e.getMessage());
            return ResponseEntity.badRequest().build();
        }
    }
    
    /**
     * 上传并解析Excel文件（一体化接口）
     */
    @PostMapping("/upload-and-parse")
    @Operation(summary = "上传并解析Excel", description = "上传Excel文件并立即解析其内容")
    @PreAuthorize("hasRole('ADMIN') or hasRole('DEVELOPER') or hasRole('DEMANDER')")
    public ResponseEntity<ApiResponse<UploadAndParseResult>> uploadAndParseExcel(
            @Parameter(description = "Excel文件") @RequestParam("file") MultipartFile file,
            @Parameter(description = "项目ID") @RequestParam("projectId") Long projectId,
            @Parameter(description = "需求提供方") @RequestParam(value = "demander", required = false) String demander,
            @Parameter(description = "描述") @RequestParam(value = "description", required = false) String description,
            HttpServletRequest httpRequest) {
        try {
            Long userId = getUserIdFromToken(httpRequest);
            
            ExcelUploadRequest request = new ExcelUploadRequest();
            request.setProjectId(projectId);
            request.setDemander(demander);
            request.setDescription(description);
            
            // 上传文件
            ExcelPlanResponse uploadResult = excelService.uploadExcel(file, request, userId);
            
            // 解析文件
            ExcelParseResult parseResult = excelService.parseExcelFile(uploadResult.getFilePath());
            
            UploadAndParseResult result = new UploadAndParseResult();
            result.setExcelPlan(uploadResult);
            result.setParseResult(parseResult);
            
            return ResponseEntity.ok(ApiResponse.success("Excel文件上传并解析成功", result));
        } catch (Exception e) {
            log.error("上传并解析Excel文件失败: {}", e.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(400, "上传并解析Excel文件失败: " + e.getMessage()));
        }
    }
    
    /**
     * 从Token中获取用户ID
     */
    private Long getUserIdFromToken(HttpServletRequest request) {
        String bearerToken = request.getHeader(tokenHeader);
        if (bearerToken != null && bearerToken.startsWith(tokenPrefix)) {
            String token = bearerToken.substring(tokenPrefix.length());
            return jwtTokenUtil.getUserIdFromToken(token);
        }
        throw new RuntimeException("无效的Token");
    }
    
    /**
     * 上传并解析结果内部类
     */
    public static class UploadAndParseResult {
        private ExcelPlanResponse excelPlan;
        private ExcelParseResult parseResult;
        
        public ExcelPlanResponse getExcelPlan() {
            return excelPlan;
        }
        
        public void setExcelPlan(ExcelPlanResponse excelPlan) {
            this.excelPlan = excelPlan;
        }
        
        public ExcelParseResult getParseResult() {
            return parseResult;
        }
        
        public void setParseResult(ExcelParseResult parseResult) {
            this.parseResult = parseResult;
        }
    }
}