package servlet;

import java.util.List;
import java.util.ArrayList;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.CargoBean;
import model.Tracking;

@WebServlet("/inbound")
public class Inbound extends HttpServlet{
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException{
        try{
            Connection con = DBUtil.getConnection();
            PreparedStatement ps = con.prepareStatement("select * from v_shipment_list;");
            ResultSet rs = ps.executeQuery();
            List<Tracking> tracks = new ArrayList<>();
            while(rs.next()){
                Tracking tracking = new Tracking();
                Timestamp createdAt = rs.getTimestamp("created_at");
                if(createdAt != null){
                    tracking.setCreatedAt(createdAt.toLocalDateTime());
                }
                tracking.setTrackingNumber(rs.getString("tracking_no"));
                tracking.setPieces(rs.getInt("pieces"));
                tracking.setWeightKg(rs.getBigDecimal("weight_kg"));
                tracking.setNote(rs.getString("note"));
                tracking.setStatus(rs.getString("status"));
                tracking.setSenderName(rs.getString("sender_name"));
                tracking.setAddress(rs.getString("address"));
                tracking.setDestCity(rs.getString("dest_city"));
                tracking.setReceiverName(rs.getString("receiver_name"));
                tracking.setReceiverPhone(rs.getString("receiver_phone"));
                tracks.add(tracking);
            }
            request.setAttribute("shipmentCount",tracks.size());
            request.setAttribute("tracks", tracks);
        }catch(Exception e){
            e.printStackTrace();
        }
    }
}
