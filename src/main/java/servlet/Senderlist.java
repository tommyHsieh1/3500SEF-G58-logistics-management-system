package servlet;

import java.util.List;
import java.util.ArrayList;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import model.User;
import model.CargoBean;


@WebServlet("/senderlist")
public class Senderlist extends HttpServlet{
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException{
        try{
            Connection con = DBUtil.getConnection();
            HttpSession session = request.getSession(false);
            User userBean =(User) session.getAttribute("userBean");
            String userId = userBean.getUserID();
            PreparedStatement check = con.prepareStatement("select * from supplier where user_id=?");
            check.setString(1, userId);
            ResultSet rs = check.executeQuery();
            rs.next();
            String sp_id = rs.getString("supplier_id");
            PreparedStatement ps = con.prepareStatement("select * from v_shipment_list where supplier_id=? ORDER BY created_at DESC");
            ps.setString(1, sp_id);
            ResultSet rs2 = ps.executeQuery();
            List<CargoBean> shipments = new ArrayList<>();
            while(rs2.next()){
                CargoBean cargo =new CargoBean();
                cargo.setTrackingNumber(rs2.getString("tracking_no"));
                cargo.setReceiverName(rs2.getString("receiver_name"));
                cargo.setReceiverPhone(rs2.getString("receiver_phone"));
                cargo.setStatus(rs2.getString("status"));
                cargo.setDestCity(rs2.getString("dest_city"));
                cargo.setAddress(rs2.getString("address"));
                cargo.setPieces(rs2.getInt("pieces"));
                cargo.setNote(rs2.getString("note"));
                cargo.setCreatedAt(rs2.getTimestamp("created_at").toLocalDateTime());
                shipments.add(cargo);
            }
                request.setAttribute("shipmentCount",shipments.size());
                request.setAttribute("shipments", shipments);
        }catch(Exception e){
            e.printStackTrace();
        }
    }
}
