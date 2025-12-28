package com.safequeue.controller;

import com.safequeue.dto.TicketRequest;
import com.safequeue.dto.TicketResponse;
import com.safequeue.model.Ticket;
import com.safequeue.service.QueueService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/queue")
@CrossOrigin(origins = "*")
public class QueueController {

    @Autowired
    private QueueService queueService;

    @PostMapping("/join/{branchId}")
    public ResponseEntity<TicketResponse> joinQueue(
            @PathVariable Long branchId,
            @RequestBody TicketRequest ticketRequest) {
        TicketResponse response = queueService.joinQueue(branchId, ticketRequest);
        return ResponseEntity.ok(response);
    }

    @GetMapping("/user/{userId}")
    public ResponseEntity<List<Ticket>> getUserTickets(@PathVariable String userId) {
        return ResponseEntity.ok(queueService.getUserTickets(userId));
    }

    @PostMapping("/cancel/{ticketId}")
    public ResponseEntity<Void> cancelTicket(@PathVariable Long ticketId) {
        queueService.cancelTicket(ticketId);
        return ResponseEntity.ok().build();
    }
}