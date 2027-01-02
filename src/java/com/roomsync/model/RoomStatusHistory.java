package com.roomsync.model;

import java.sql.Timestamp;

public class RoomStatusHistory {
    private int historyId;
    private String oldStatus;
    private String newStatus;
    private String reason;
    private Timestamp changedAt;
    private int roomId;
    private String changedBy;

    // Extra fields resulting from a JOIN for JSP display
    private String roomName;
    private String changedByName;

    public RoomStatusHistory() {}

    public int getHistoryId() { 
        return historyId; 
    }
    public void setHistoryId(int historyId) { 
        this.historyId = historyId; 
    }

    public String getOldStatus() { 
        return oldStatus; 
    }
    public void setOldStatus(String oldStatus) { 
        this.oldStatus = oldStatus; 
    }

    public String getNewStatus() { 
        return newStatus; 
    }
    public void setNewStatus(String newStatus) { 
        this.newStatus = newStatus; 
    }

    public String getReason() { 
        return reason; 
    }
    public void setReason(String reason) { 
        this.reason = reason; 
    }

    public Timestamp getChangedAt() { 
        return changedAt; 
    }
    public void setChangedAt(Timestamp changedAt) { 
        this.changedAt = changedAt; 
    }

    public int getRoomId() { return roomId; 
    }
    public void setRoomId(int roomId) { 
        this.roomId = roomId; 
    }

    public String getChangedBy() { 
        return changedBy; 
    }
    public void setChangedBy(String changedBy) { 
        this.changedBy = changedBy; 
    }

    public String getRoomName() { 
        return roomName; 
    }
    public void setRoomName(String roomName) { 
        this.roomName = roomName; 
    }

    public String getChangedByName() { 
        return changedByName; 
    }
    public void setChangedByName(String changedByName) { 
        this.changedByName = changedByName; 
    }
}