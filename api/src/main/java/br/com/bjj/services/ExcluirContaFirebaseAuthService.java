package br.com.bjj.services;


import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.FirebaseAuthException;
import lombok.extern.java.Log;
import org.springframework.stereotype.Service;

@Service
@Log
public class ExcluirContaFirebaseAuthService {

    public boolean excluir(String uid) {
        try {
            FirebaseAuth firebaseAuth = FirebaseAuth.getInstance();
            firebaseAuth.deleteUser(uid);
            return true;
        } catch (FirebaseAuthException e) {
            log.severe("Erro ao excluir conta do Firebase Auth: " + e.getMessage());
            return false;
        }

    }

}
