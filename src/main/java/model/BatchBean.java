package model;

public class BatchBean {

    private String batchNo;
    private String destCity;
    private String driver;
    private String vehicle;
    private int shipmentCount;
    private int pieces;
    private String plannedDispatch;
    private String dispatchedAt;
    private String status;
    private String note;

    public BatchBean() {
    }

    public String getBatchNo() {
        return batchNo;
    }

    public void setBatchNo(String batchNo) {
        this.batchNo = batchNo;
    }

    public String getDestCity() {
        return destCity;
    }

    public void setDestCity(String destCity) {
        this.destCity = destCity;
    }

    public String getDriver() {
        return driver;
    }

    public void setDriver(String driver) {
        this.driver = driver;
    }

    public String getVehicle() {
        return vehicle;
    }

    public void setVehicle(String vehicle) {
        this.vehicle = vehicle;
    }

    public int getShipmentCount() {
        return shipmentCount;
    }

    public void setShipmentCount(int shipmentCount) {
        this.shipmentCount = shipmentCount;
    }

    public int getPieces() {
        return pieces;
    }

    public void setPieces(int pieces) {
        this.pieces = pieces;
    }

    public String getPlannedDispatch() {
        return plannedDispatch;
    }

    public void setPlannedDispatch(String plannedDispatch) {
        this.plannedDispatch = plannedDispatch;
    }

    public String getDispatchedAt() {
        return dispatchedAt;
    }

    public void setDispatchedAt(String dispatchedAt) {
        this.dispatchedAt = dispatchedAt;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getNote() {
        return note;
    }

    public void setNote(String note) {
        this.note = note;
    }
}
