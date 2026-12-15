/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.roomsync.model;

import java.sql.Date;
import java.sql.Time;

public class Booking {
    private int bookingId;
    private Date bookingDate;
    private int pax;
    private String purpose;
    private Time startTime;
    private Time endTime;
    private String bookingStatus;
    private int userId;
    private int roomId;
    // Medan tambahan untuk paparan JOIN (Nama Bilik & Nama Pelajar)
    private String roomName;
    private String userName;

    public Booking() {}

    public int getBookingId() { 
        return bookingId; 
    }
    public void setBookingId(int bookingId) { 
        this.bookingId = bookingId; 
    }
    public Date getBookingDate() { 
        return bookingDate; 
    }
    public void setBookingDate(Date bookingDate) { 
        this.bookingDate = bookingDate; 
    }
    public int getPax() { 
        return pax; 
    }
    public void setPax(int pax) { 
        this.pax = pax; 
    }
    public String getPurpose() { 
        return purpose; 
    }
    public void setPurpose(String purpose) { 
        this.purpose = purpose; 
    }
    public Time getStartTime() { 
        return startTime; 
    }
    public void setStartTime(Time startTime) { 
        this.startTime = startTime; 
    }
    public Time getEndTime() { 
        return endTime; 
    }
    public void setEndTime(Time endTime) { 
        this.endTime = endTime; 
    }
    public String getBookingStatus() { 
        return bookingStatus; 
    }
    public void setBookingStatus(String bookingStatus) { 
        this.bookingStatus = bookingStatus; 
    }
    public int getUserId() { 
        return userId; 
    }
    public void setUserId(int userId) { 
        this.userId = userId; 
    }
    public int getRoomId() { 
        return roomId; 
    }
    public void setRoomId(int roomId) { 
        this.roomId = roomId; 
    }
    public String getRoomName() { 
        return roomName; 
    }
    public void setRoomName(String roomName) { 
        this.roomName = roomName; 
    }
    public String getUserName() { 
        return userName; 
    }
    public void setUserName(String userName) { 
        this.userName = userName; 
    }
}