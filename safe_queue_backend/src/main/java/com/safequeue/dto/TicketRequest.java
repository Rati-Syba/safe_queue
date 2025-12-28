package com.safequeue.dto;

public class TicketRequest {
    private String userId;
    private String service;
    private String time;

    public TicketRequest() {}

    public TicketRequest(String userId, String service, String time) {
        this.userId = userId;
        this.service = service;
        this.time = time;
    }

    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }
    public String getService() { return service; }
    public void setService(String service) { this.service = service; }
    public String getTime() { return time; }
    public void setTime(String time) { this.time = time; }
}
