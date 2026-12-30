package com.traffic.model;

public class Vehicle {
    private String vehicleId;
    private String plateNumber;
    private String model;
    private String driverId;
    private String driverName; // For display purposes

    public Vehicle() {}
    
    public Vehicle(String vehicleId, String plateNumber, String model, String driverId) {
        this.vehicleId = vehicleId;
        this.plateNumber = plateNumber;
        this.model = model;
        this.driverId = driverId;
    }

    // Getters
    public String getVehicleId()   { return vehicleId; }
    public String getPlateNumber() { return plateNumber; }
    public String getModel()       { return model; }
    public String getDriverId()    { return driverId; }
    public String getDriverName()  { return driverName; }
    
    // Setters
    public void setVehicleId(String id)    { vehicleId = id; }
    public void setPlateNumber(String num) { plateNumber = num; }
    public void setModel(String model)     { this.model = model; }
    public void setDriverId(String id)     { driverId = id; }
    public void setDriverName(String name) { driverName = name; }
    
    @Override
    public String toString() {
        return "Vehicle{" +
                "vehicleId='" + vehicleId + '\'' +
                ", plateNumber='" + plateNumber + '\'' +
                ", model='" + model + '\'' +
                ", driverId='" + driverId + '\'' +
                '}';
    }
}