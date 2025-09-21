package com.flowplan.entity;

import jakarta.persistence.*;
import lombok.Data;
import lombok.EqualsAndHashCode;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import lombok.experimental.SuperBuilder;

/**
 * Excel-待办关联实体类
 */
@Entity
@Table(name = "excel_todo_rel")
@Data
@SuperBuilder
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode(callSuper = true)
public class ExcelTodoRel extends BaseEntity {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    /**
     * Excel计划ID
     */
    @Column(name = "excel_id")
    private Long excelId;
    
    /**
     * Excel计划
     */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "excel_id")
    private ExcelPlan excelPlan;
    
    /**
     * 待办ID
     */
    @Column(name = "todo_id")
    private Long todoId;
    
    /**
     * 待办任务
     */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "todo_id")
    private Todo todo;
    
    /**
     * 关联类型：DERIVED-衍生关系, REFERENCED-引用关系
     */
    @Column(name = "relation_type", length = 20)
    private String relationType = "DERIVED";
}