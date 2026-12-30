package com.traffic.util;

import org.mindrot.jbcrypt.BCrypt;

/**
 * Run this class once as a standalone Java application in NetBeans
 * to generate the correct BCrypt hash for any password.
 *
 * Right-click this file in NetBeans -> Run File
 * Copy the printed hash and paste it into your Users table.
 */
public class GenerateHash {

    public static void main(String[] args) {

        String[] passwords = {"admin123", "officer123", "manager123", "driver123"};

        for (String pw : passwords) {
            String hash = BCrypt.hashpw(pw, BCrypt.gensalt(10));
            System.out.println("Password : " + pw);
            System.out.println("Hash     : " + hash);
            System.out.println("Verify   : " + BCrypt.checkpw(pw, hash));
            System.out.println("---");
        }
    }
}
