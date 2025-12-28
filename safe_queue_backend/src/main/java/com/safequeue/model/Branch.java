package com.safequeue.model;

import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "branches")
public class Branch {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String name;
    private Integer currentToken;
    private Integer lastIssuedToken;

    public Integer getLastIssuedNumber() {
        return lastIssuedToken;
    }

    public void setLastIssuedNumber(Integer token) {
        this.lastIssuedToken = token;
    }

    // Getters and Setters (Required for JPA)
    public Long getId() { return id; }
    public String getName() { return name; }
    public Integer getCurrentToken() { return currentToken; }
    public void setCurrentToken(Integer token) { this.currentToken = token; }
    public Integer getLastIssuedToken() { return lastIssuedToken; }
    public void setLastIssuedToken(Integer token) { this.lastIssuedToken = token; }
}