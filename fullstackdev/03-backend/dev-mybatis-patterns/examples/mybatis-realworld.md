# MyBatis 实战示例

```java
// ResultMap 复用
<resultMap id="BaseResultMap" type="com.example.User">
    <id column="id" property="id"/>
    <result column="user_name" property="userName"/>
</resultMap>

// ⚠️ 反例对照：association 嵌套 select 会触发 N+1（每条主查询额外一次部门查询）
// 生产环境应改用 Join + columnPrefix（见 SKILL.md 模式 2），此处仅作语法演示
<resultMap id="UserWithDept" extends="BaseResultMap" type="com.example.UserVO">
    <association property="dept" javaType="Department" column="dept_id" select="selectDeptById"/>
</resultMap>

// 动态SQL防注入
<select id="findByCondition" resultMap="BaseResultMap">
    SELECT * FROM sys_user
    <where>
        <if test="username != null">AND user_name LIKE CONCAT('%',#{username},'%')</if>
    </where>
    ORDER BY ${orderBy}  <!-- 必须白名单校验 -->
</select>
```

---

> 来源：[https://mybatis.org/mybatis-3/](https://mybatis.org/mybatis-3/)
