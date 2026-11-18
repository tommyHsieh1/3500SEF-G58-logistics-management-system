package model;

public class User{
    private String userID;
    private String userEmail;
    private String passwordHash ;

    public User(){

    }

    public void setUserID(String id){
        this.userID=id;
    }

    public String getUserID(){
        return userID;
    }
    public void setUserEmail(String e){
        this.userEmail=e;
    }

    public String getUserEmail(){
        return userEmail;
    }
    public void setpasswordHash (String pw){
        this.passwordHash =pw;
    }

}