package br.com.bjj.data;

import br.com.bjj.models.Admin;
import br.com.bjj.repositories.AdminRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.util.UUID;

@Component
@RequiredArgsConstructor
public class DataSeeder implements CommandLineRunner {
    private final AdminRepository repo;
    private final PasswordEncoder encoder;

    @Override
    public void run(String... args) {
//        if (repo.count() == 0) {
//            repo.save(new Admin(UUID.randomUUID().toString(), "admin",
//                    encoder.encode("123456"), true));
//        }

    }
}