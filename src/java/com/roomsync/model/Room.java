/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.roomsync.model;

public class Room {
    private int roomId;
    private String roomName;
    private int capacity;
    private String facilities;
    private String roomStatus;

    public Room() {}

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
    public int getCapacity() { 
        return capacity; 
    }
    public void setCapacity(int capacity) { 
        this.capacity = capacity; 
    }
    public String getFacilities() { 
        return facilities; 
    }
    public void setFacilities(String facilities) { 
        this.facilities = facilities; 
    }
    public String getRoomStatus() { 
        return roomStatus; 
    }
    public void setRoomStatus(String roomStatus) { 
        this.roomStatus = roomStatus; 
    }
}