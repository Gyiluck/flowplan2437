package com.flowplan.entity;

import jakarta.persistence.*;
import lombok.Data;
import lombok.EqualsAndHashCode;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import lombok.experimental.SuperBuilder;

import java.util.List;

/**
 * Excel计划实体类
 */
@Entity
@Table(name = "excel_plan")
@Data
@SuperBuilder
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode(callSuper = true)
public class ExcelPlan extends BaseEntity {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    /**
     * 关联项目ID
     */
    @Column(name = "project_id", nullable = false)
    private Long projectId;
    
    /**
     * 关联项目
     */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "project_id", insertable = false, updatable = false)
    private Project project;
    
    /**
     * Excel文件名
     */
    @Column(name = "file_name", nullable = false)
    private String fileName;
    
    /**
     * 文件路径
     */
    @Column(name = "file_path", nullable = false, length = 500)
    private String filePath;
    
    /**
     * 文件大小(字节)
     */
    @Column(name = "file_size")
    private Long fileSize;
    
    /**
     * Sheet页名称列表(JSON格式)
     */
    @Column(name = "sheet_names", columnDefinition = "jsonb")
    private String sheetNames;
    
    /**
     * 需求提供方
     */
    @Column(name = "demander", length = 100)
    private String demander;
    
    /**
     * 上传用户ID
     */
    @Column(name = "upload_user_id", nullable = false)
    private Long uploadUserId;
    
    /**
     * 上传用户
     */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "upload_user_id", insertable = false, updatable = false)
    private SysUser uploadUser;
    
    /**
     * Excel与待办的关联关系
     */
    @OneToMany(mappedBy = "excelPlan", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private List<ExcelTodoRel> todoRelations;
}