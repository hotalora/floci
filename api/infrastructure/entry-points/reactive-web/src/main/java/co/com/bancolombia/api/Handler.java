package co.com.bancolombia.api;

import lombok.RequiredArgsConstructor;
import lombok.extern.log4j.Log4j2;
import org.springframework.stereotype.Component;
import org.springframework.web.reactive.function.server.ServerRequest;
import org.springframework.web.reactive.function.server.ServerResponse;
import reactor.core.publisher.Mono;

@Log4j2
@Component
@RequiredArgsConstructor
public class Handler {

    public Mono<ServerResponse> listenPOSTUseCase(ServerRequest serverRequest) {
        log.info(
                "AUTHORIZATION REQUEST: {} {}",
                serverRequest.method(),
                serverRequest.path()
        );
        var responseCode = serverRequest.headers()
                .firstHeader("response-code");

        var status = responseCode != null
                ? Integer.parseInt(responseCode)
                : 200;

        return ServerResponse
                .status(status)
                .bodyValue("");
    }
}