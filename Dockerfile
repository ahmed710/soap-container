    ############################
    # Stage 1 Extract SoapUI
    ############################
    FROM eclipse-temurin:11-jre AS soapui-extractor

    ENV SOAPUI_HOME=/opt/soapui

    RUN mkdir -p ${SOAPUI_HOME}
    COPY SoapUI-5.7.2-linux-bin.tar.gz /tmp/


    RUN tar -xzf /tmp/SoapUI-5.7.2-linux-bin.tar.gz -C /opt && \    
        mv /opt/SoapUI-5.7.2/* ${SOAPUI_HOME} && \
        rm -rf /tmp/SoapUI-5.7.2-linux-bin.tar.gz


    ############################
    # Stage 2 Final Image
    ############################
    FROM eclipse-temurin:11-jre

    ENV SOAPUI_HOME=/opt/soapui
    ENV PATH=$PATH:${SOAPUI_HOME}/bin

    RUN mkdir -p ${SOAPUI_HOME} /app/reports
    COPY --from=soapui-extractor ${SOAPUI_HOME} ${SOAPUI_HOME}

    WORKDIR /app
    COPY . /app

    # This line fixes the BOM and the CRLF line endings
    RUN sed -i '1s/^\xef\xbb\xbf//' /app/run.sh && \
        sed -i 's/\r$//' /app/run.sh && \
        chmod +x /app/run.sh && \
        chmod +x ${SOAPUI_HOME}/bin/testrunner.sh

    ENTRYPOINT ["/bin/sh", "/app/run.sh"]