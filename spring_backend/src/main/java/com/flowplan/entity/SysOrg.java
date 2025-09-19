package com.flowplan.entity;

import jakarta.persistence.*;
import lombok.Data;
import lombok.EqualsAndHashCode;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import lombok.experimental.SuperBuilder;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 组织实体类
 */
@Entity
@Table(name = "sys_org")
@Data
@SuperBuilder
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode(callSuper = true)
public class SysOrg extends BaseEntity {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    /**
     * 组织名称
     */
    @Column(name = "org_name", nullable = false, length = 100)
    private String orgName;
    
    /**
     * 组织编码
     */
    @Column(name = "org_code", nullable = false, unique = true, length = 50)
    private String orgCode;
    
    /**
     * 父组织ID
     */
    @Column(name = "parent_id")
    private Long parentId;
    
    /**
     * 父组织
     */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "parent_id", insertable = false, updatable = false)
    private SysOrg parent;
    
    /**
     * 子组织列表
     */
    @OneToMany(mappedBy = "parent", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private List<SysOrg> children;
    
    /**
     * 组织下的用户列表
     */
    @OneToMany(mappedBy = "org", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private List<SysUser> users;
}