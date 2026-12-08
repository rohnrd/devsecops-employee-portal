package com.devsecops.portal;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.LocalDate;
@Entity @Table(name="employees") public class Employee {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) public Long id;
 @Column(nullable=false,length=80) public String firstName;
 @Column(nullable=false,length=80) public String lastName;
 @Column(nullable=false,unique=true,length=254) public String email;
 @Column(nullable=false,length=80) public String department;
 @Column(nullable=false,precision=14,scale=2) public BigDecimal salary;
 @Column(nullable=false) public LocalDate hireDate;
 public Employee() {}
}
