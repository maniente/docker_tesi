FROM osrf/ros:humble-desktop

ENV DEBIAN_FRONTEND=noninteractive
ENV ROS_WS=/ros2_ws
SHELL ["/bin/bash", "-c"]

# Aggiunti flag per forzare IPv4 e abilitare i retry, per prevenire timeout su WSL 2
RUN apt-get update -o Acquire::ForceIPv4=true -o Acquire::Retries=3 && apt-get install -y \
    git wget curl build-essential python3-colcon-common-extensions python3-rosdep python3-vcstool \
    && rm -rf /var/lib/apt/lists/*

WORKDIR ${ROS_WS}
RUN mkdir -p src/my_projects

# Clone repositories (fetching the specific branch for abb_ros2), import vcs, install system dependencies, and build
RUN cd src && \
    git clone https://github.com/maniente/ros2-cubeeye2.0-real-use.git && \
    cd my_projects && \
    git clone -b add-new-robot-support https://github.com/maniente/abb_ros2.git && \
    cd ${ROS_WS} && \
    vcs import src < src/my_projects/abb_ros2/abb.repos && \
    apt-get update -o Acquire::ForceIPv4=true -o Acquire::Retries=3 && \
    rosdep update && \
    rosdep install -i --from-path src --rosdistro humble -y && \
    rm -rf /var/lib/apt/lists/* && \
    source /opt/ros/humble/setup.bash && \
    colcon build --symlink-install

RUN echo "source /opt/ros/humble/setup.bash" >> ~/.bashrc && \
    echo "source ${ROS_WS}/install/setup.bash" >> ~/.bashrc

CMD ["bash"]