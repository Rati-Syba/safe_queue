package com.safequeue.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.google.cloud.firestore.Firestore;
import com.safequeue.repository.BranchRepository;
import com.safequeue.model.Branch;
import com.safequeue.dto.TicketResponse;
import com.safequeue.dto.TicketRequest;
import com.safequeue.model.Ticket;
import com.safequeue.repository.TicketRepository;

import java.util.Map;
import java.util.HashMap;
import java.util.List;

@Service
public class QueueService {
    @Autowired private BranchRepository branchRepo;
    @Autowired private Firestore firestore; // Firebase Admin SDK
    @Autowired private TicketRepository ticketRepo;

    @Transactional
    public TicketResponse joinQueue(Long branchId, TicketRequest ticketRequest) {
        // 1. Get the branch and LOCK it
        Branch branch = branchRepo.findByIdWithLock(branchId)
                .orElseThrow(() -> new RuntimeException("Branch not found"));

        // 2. Increment the ticket
        int myNumber = branch.getLastIssuedNumber() + 1;
        branch.setLastIssuedNumber(myNumber);
        branchRepo.save(branch);

        // 3. Sync to Firebase for Real-time Flutter updates
        Map<String, Object> update = new HashMap<>();
        update.put("lastIssued", myNumber);
        firestore.collection("live_queues").document(branchId.toString()).update(update);

        // 4. Use service and time from ticketRequest (can be stored or logged as needed)
        String service = ticketRequest.getService();
        String time = ticketRequest.getTime();
        // TODO: Save service/time to DB if you have a Ticket entity

        // 4. Save ticket to DB
        Ticket ticket = new Ticket(ticketRequest.getUserId(), branchId, service, time, "waiting");
        ticketRepo.save(ticket);
        return new TicketResponse(ticketRequest.getUserId(), myNumber, branch.getName(), service, time);
    }

    public List<Ticket> getUserTickets(String userId) {
        return ticketRepo.findByUserId(userId);
    }

    @Transactional
    public void cancelTicket(Long ticketId) {
        Ticket ticket = ticketRepo.findById(ticketId).orElseThrow(() -> new RuntimeException("Ticket not found"));
        ticket.setStatus("cancelled");
        ticketRepo.save(ticket);
    }
}
