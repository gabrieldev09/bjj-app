package br.com.bjj.rest.tokens;


import br.com.bjj.security.UsuarioAutenticado;
import br.com.bjj.services.RegistrarFcmTokenService;
import lombok.AllArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping(path = "/tokens")
@AllArgsConstructor
public class PostFcmTokenResource {

    public record FcmToken(String fcmToken) {}

    private final RegistrarFcmTokenService fcmTokenService;
                   
    @RequestMapping(path = "/fcm", method = RequestMethod.POST)
    public ResponseEntity<?> registrar(@RequestBody FcmToken dto, @AuthenticationPrincipal UsuarioAutenticado usuario) {
        fcmTokenService.registrar(new RegistrarFcmTokenService.FcmToken(dto.fcmToken), usuario.getUid());
        return ResponseEntity.status(HttpStatus.OK).build();
    }
}
