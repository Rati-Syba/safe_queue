package com.safequeue.dto;

public class TicketResponse {
    private String userId;
    private int ticketNumber;
    private String branchName;
    private String service;
    private String time;

    public TicketResponse(String userId, int ticketNumber, String branchName, String service, String time) {
        this.userId = userId;
        this.ticketNumber = ticketNumber;
        this.branchName = branchName;
        this.service = service;
        this.time = time;
    }

    public String getUserId() {
        return userId;
    }

    public int getTicketNumber() {
        return ticketNumber;
    }

    public String getBranchName() {
        return branchName;
    }

    public String getService() {
        return service;
    }

    public String getTime() {
        return time;
    }
}