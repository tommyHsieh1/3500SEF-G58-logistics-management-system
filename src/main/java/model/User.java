package model;

public class User{
    private String userID;
    private String passwordHash ;

    public User(){

    }

    public void setUserID(String id){
        this.userID=id;
    }

    public String getUserID(){
        return userID;
    }
    public void setpasswordHash (String pw){
        this.passwordHash =pw;
    }

}